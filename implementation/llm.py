import time
import random
import re
from typing import Protocol


# Remove markdown code fences (```python ... ```), se o modelo embrulhar.
_FENCE_OPEN = re.compile(r"^\s*```(?:python|py)?\s*\n", flags=re.IGNORECASE)
_FENCE_CLOSE = re.compile(r"\n```\s*$")


def _strip_code_fences(text: str) -> str:
    text = _FENCE_OPEN.sub("", text)
    text = _FENCE_CLOSE.sub("", text)
    return text.strip() + "\n"


class LLM(Protocol):
    def draw_sample(self, prompt: str) -> str:
        ...


_CODE_SYSTEM_PROMPT = (
    "You are an expert Data Scientist and Python programmer. "
    "Your task is to write Python code to solve a machine learning problem. "
    "Return ONLY the Python code: no explanation, no prose, no markdown fences."
)


class ClaudeLLM:
    """Gerador de solucoes via Claude (Anthropic SDK) para o FUTS `generate_fn`.

    Implementa o mesmo protocolo `LLM` que `GeminiLLM`: `draw_sample(prompt)`
    devolve uma string de codigo Python pronta pra rodar no Sandbox.

    Padroes (skill claude-api): modelo `claude-opus-4-8`, adaptive thinking,
    e streaming + `get_final_message()` para nao estourar timeout em outputs
    longos. `effort` controla profundidade/custo (use "xhigh" para coding mais
    capaz; "low"/"medium" para busca mais barata). O modelo NAO e' rebaixado
    por custo automaticamente — escolha explicita do chamador.
    """

    def __init__(
        self,
        api_key: str | None = None,
        model_name: str = "claude-opus-4-8",
        max_tokens: int = 16000,
        effort: str = "high",
    ):
        # Import tardio pra que importar este modulo nao exija o SDK quando
        # so o GeminiLLM for usado.
        import anthropic

        self._anthropic = anthropic
        # api_key=None -> resolve de ANTHROPIC_API_KEY / perfil `ant login`.
        self.client = anthropic.Anthropic(api_key=api_key) if api_key else anthropic.Anthropic()
        self.model_name = model_name
        self.max_tokens = max_tokens
        self.effort = effort

    def draw_sample(self, prompt: str) -> str:
        full_prompt = f"--- BEGIN PROMPT ---\n{prompt}\n--- END PROMPT ---"
        max_retries = 5
        base_delay = 5
        for attempt in range(max_retries):
            try:
                # Streaming evita timeout de HTTP em max_tokens alto + thinking.
                with self.client.messages.stream(
                    model=self.model_name,
                    max_tokens=self.max_tokens,
                    system=_CODE_SYSTEM_PROMPT,
                    thinking={"type": "adaptive"},
                    output_config={"effort": self.effort},
                    messages=[{"role": "user", "content": full_prompt}],
                ) as stream:
                    message = stream.get_final_message()

                # Defesa: classificadores podem recusar (HTTP 200, stop_reason).
                if message.stop_reason == "refusal":
                    raise RuntimeError(
                        "Claude recusou o pedido (stop_reason=refusal). "
                        "Revise o prompt do problema."
                    )

                content = "".join(
                    block.text for block in message.content if block.type == "text"
                )
                return _strip_code_fences(content)
            except self._anthropic.RateLimitError:
                if attempt < max_retries - 1:
                    delay = base_delay * (2 ** attempt) + random.uniform(0, 1)
                    print(f"  [!] Rate limited (429). Retrying in {delay:.1f}s...")
                    time.sleep(delay)
                else:
                    raise
            except self._anthropic.APIConnectionError:
                if attempt < max_retries - 1:
                    delay = base_delay * (2 ** attempt) + random.uniform(0, 1)
                    print(f"  [!] Connection error. Retrying in {delay:.1f}s...")
                    time.sleep(delay)
                else:
                    raise
            except self._anthropic.APIStatusError as e:
                # 5xx/overloaded e' retryavel; 4xx nao.
                if e.status_code >= 500 and attempt < max_retries - 1:
                    delay = base_delay * (2 ** attempt) + random.uniform(0, 1)
                    print(f"  [!] API {e.status_code}. Retrying in {delay:.1f}s...")
                    time.sleep(delay)
                else:
                    print(f"Claude API Error: {e}")
                    raise
        raise RuntimeError("draw_sample: esgotou as tentativas sem retorno.")


class GeminiLLM:
    def __init__(self, api_key: str, model_name: str = "gemini-2.5-flash-image"):
        from google import genai

        self.client = genai.Client(api_key=api_key, vertexai=False)
        self.model_name = model_name

    def draw_sample(self, prompt: str) -> str:
        full_prompt = f"""
You are an expert Data Scientist and Python programmer.
Your task is to write Python code to solve a machine learning problem.
Return ONLY the python code.

--- BEGIN PROMPT ---
{prompt}
--- END PROMPT ---
"""
        max_retries = 5
        base_delay = 5
        for attempt in range(max_retries):
            try:
                response = self.client.models.generate_content(
                    model=self.model_name,
                    contents=full_prompt
                )
                content = response.text

                # Clean up markdown code blocks if present
                content = re.sub(r'^```python\n', '', content, flags=re.MULTILINE)
                content = re.sub(r'^```\n', '', content, flags=re.MULTILINE)
                content = re.sub(r'\n```$', '', content, flags=re.MULTILINE)

                return content
            except Exception as e:
                if "429" in str(e) and attempt < max_retries - 1:
                    delay = base_delay * (2 ** attempt) + random.uniform(0, 1)
                    print(f"  [!] Rate limited (429). Retrying in {delay:.1f}s...")
                    time.sleep(delay)
                else:
                    print(f"Gemini API Error: {e}")
                    raise e
