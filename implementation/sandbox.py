# Copyright 2026 Google LLC.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Sandbox de execucao do FUTS — roda o programa gerado pelo LLM, chama
`function_to_run(test_input)` e devolve `(resultado, sucesso)`.

ISOLAMENTO: cada execucao roda num SUBPROCESSO separado, em um diretorio
temporario proprio, com timeout (kill em estouro). Isso da isolamento de
PROCESSO + limite de tempo — NAO e' um sandbox de seguranca. O codigo
gerado roda com os mesmos privilegios do usuario; ele pode ler/escrever o
filesystem e fazer rede. Para executar codigo nao-confiavel de verdade,
embrulhe esta classe num container (Docker/gVisor/nsjail) ou num runner
remoto. Para o uso de pesquisa do ERA (codigo gerado pelo proprio LLM do
dono, em maquina local) o isolamento de processo + timeout e' o suficiente.

Contrato de I/O com o resto do ERA (ver playground_s3e1.py):
  Sandbox(timeout_seconds=60).run(program, function_to_run, test_input)
    - program: codigo Python que DEFINE `function_to_run`.
    - function_to_run: nome (str) da funcao a invocar; recebe `test_input`.
    - test_input: valor JSON-serializavel (ou None) passado a funcao.
  -> (resultado, True)  quando roda e serializa a saida (ex: predicoes),
     (mensagem_de_erro, False)  em erro de import/execucao/timeout.
A saida e' serializada via JSON (numpy/pandas viram listas via .tolist()),
entao o resultado volta como tipos Python puros (ex: list[float]).
"""

import json
import os
import subprocess
import sys
import tempfile
from typing import Any, Tuple


# Harness anexado ao programa: carrega `test_input`, chama a funcao alvo e
# grava a saida serializada (JSON) num arquivo conhecido. numpy/pandas e
# escalares numpy viram tipos nativos via .tolist()/.item().
_HARNESS_TEMPLATE = """

# --- FUTS sandbox harness (auto-anexado) ---
import json as _futs_json


def _futs_default(o):
    if hasattr(o, "tolist"):
        return o.tolist()
    if hasattr(o, "item"):
        return o.item()
    raise TypeError("nao serializavel: " + repr(type(o)))


_futs_test_input = _futs_json.loads({test_input_json!r})
_futs_result = {function_to_run}(_futs_test_input)
with open({out_path!r}, "w", encoding="utf-8") as _futs_f:
    _futs_json.dump(_futs_result, _futs_f, default=_futs_default)
"""


class Sandbox:
    """Sandbox for executing generated code (subprocess + timeout)."""

    def __init__(self, timeout_seconds: int = 60):
        self.timeout_seconds = timeout_seconds

    def run(
        self,
        program: str,
        function_to_run: str,
        test_input: Any = None,
    ) -> Tuple[Any, bool]:
        """Roda `function_to_run(test_input)` definido em `program`.

        Devolve `(resultado, sucesso)`. Em qualquer falha (import, excecao,
        timeout, saida nao-serializavel) devolve `(<detalhe do erro>, False)`
        — o chamador (PlaygroundExecutor) trata como solucao invalida.
        """
        if not function_to_run.isidentifier():
            return (f"function_to_run invalido: {function_to_run!r}", False)

        try:
            test_input_json = json.dumps(test_input)
        except (TypeError, ValueError):
            # test_input nao-JSON: cai pra None (ex: o wrapper do playground
            # ignora o arg de qualquer forma).
            test_input_json = "null"

        with tempfile.TemporaryDirectory(prefix="futs_sandbox_") as tmpdir:
            out_path = os.path.join(tmpdir, "result.json")
            script_path = os.path.join(tmpdir, "program.py")

            harness = _HARNESS_TEMPLATE.format(
                test_input_json=test_input_json,
                function_to_run=function_to_run,
                out_path=out_path,
            )
            with open(script_path, "w", encoding="utf-8") as f:
                f.write(program)
                f.write(harness)

            try:
                proc = subprocess.run(
                    [sys.executable, script_path],
                    cwd=tmpdir,
                    capture_output=True,
                    text=True,
                    timeout=self.timeout_seconds,
                )
            except subprocess.TimeoutExpired:
                return (f"Timeout (> {self.timeout_seconds}s)", False)
            except Exception as e:  # falha ao lancar o subprocesso
                return (f"Falha ao iniciar o subprocesso: {e}", False)

            if proc.returncode != 0:
                err = (proc.stderr or proc.stdout or "").strip()
                return (err[-2000:] or f"exit code {proc.returncode}", False)

            if not os.path.exists(out_path):
                err = (proc.stderr or proc.stdout or "").strip()
                return (
                    f"Sem saida serializada. stderr: {err[-1000:]}",
                    False,
                )

            try:
                with open(out_path, "r", encoding="utf-8") as f:
                    result = json.load(f)
            except (OSError, json.JSONDecodeError) as e:
                return (f"Falha ao ler a saida: {e}", False)

            return (result, True)
