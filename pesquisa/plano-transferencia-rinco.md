# Plano de transferência: do conhecimento da pesquisa → app Rinco

**Origem:** `c:\Users\allan\Documents\ERA\pesquisa\` (mapa de literatura, hipóteses, métodos, `topology.R`, recorte eco/clima).
**Destino:** `C:\Users\allan\Documents\UNIRIO\gerenciador-posdoc` (repo `allan-sanches/rinco`).
**Data:** 2026-06-23.
**Regra de ouro a respeitar (CLAUDE.md do Rinco):** métricas SEMPRE no R (nunca JS); libs que tocam credenciais/FS são `server-only`; Zod nas fronteiras; naming espelha API; toda mudança de UI atualiza a Storybook; TS estrito; multi-tenant (`userId` em toda tabela nova).

---

## Visão geral — 4 blocos
- **A. Núcleo analítico** (o que falta): `topology.R` + endpoint + runner + UI. Encaixa limpo, baixo risco.
- **B. Dados** que H2/H3 exigem e ainda não existem: maintainers/reverse-deps (autor↔pacote + influenciador), snapshots temporais (persistência), recorte eco/clima, enriquecimento OpenAlex.
- **C. ERA** (sub-projeto preditivo, mais ortogonal).
- **D. Fixes + reorientação do roadmap + FAIR.**

---

## Bloco A — Núcleo analítico de Ciência de Redes
1. **`scripts/r/R/topology.R`** ← copiar de `pesquisa/topology.R`. Espelha o padrão `*_process` puro de `bipartite.R`. 4 ops: `robustness` (H1), `centrality` (H3), `persistence` (H2), `congruence` (H2).
2. **`scripts/r/topology.R`** — wrapper fino (`source("R/topology.R"); topology_main()`), igual ao de `bipartite.R`.
3. **`scripts/r/tests/testthat/test-topology.R`** — testes com grafos sintéticos (bipartido pequeno + deps); cobre as 4 ops. Roda na matriz R 4.3/4.4/4.5 do `r-tests.yml`.
4. **`r-api/plumber.R`** — novo endpoint `POST /topology` (mesmo molde de `/graph`): recebe `{op, graph|snapshots|tech/social, opts}`, chama as funções, devolve JSON.
5. **`r-api/Dockerfile`** — adicionar `poweRlaw` ao `install.packages` (igraph, bipartite, jsonlite já estão).
6. **`lib/r-topology.ts`** (`server-only`) — runner com fallback **cloud→local→indisponível**, reusando `lib/r-cloud.ts` e o spawn de `lib/r-engine.ts`; respeitar o **bloqueio de R local em prod** (usa cloud no Vercel). Saída validada por **Zod**.
7. **`app/api/networks/[id]/topology/route.ts`** — rota que pega a rede persistida, monta o input e chama o runner; grava o resultado como **run** (herda seed/SHA/FAIR).
8. **`lib/mcp/tools/query-network.ts`** — estender para expor centralidades/robustez por nó (hoje só degree/weight).
9. **UI `app/redes/[id]`** — aba "Topologia": σ small-world + power-law (H1), curva de ataque dirigido vs aleatório (H1/H3), ranking de influenciadores + extinção secundária (H3), NMI técnico×social (H2). **Atualizar a Storybook** dos componentes novos.

## Bloco B — Dados que faltam
10. **Autor↔pacote real (H2/H3):** hoje autores vêm de strings do Zotero. Adicionar coleta de **`Maintainer`/`Authors@R`** do CRAN (em `scripts/r/R/package-deps.R` ou novo `cran-maintainers.R`) → popular um campo/tabela de mantenedores. Necessário para identificar influenciadores e a bipartida autor↔pacote do ecossistema (não só dos artigos).
11. **Reverse-dependencies (proxy "content value" de Farias):** estender `package-deps.R`/`lib/mcp/cran-deps.ts` para `tools::package_dependencies(reverse=TRUE)`.
12. **Snapshots temporais (H2 persistência):** nova tabela `network_snapshots` (Drizzle, com `userId`, `networkId`, `windowLabel`, `takenAt`, `payload`), OU versionar `data/networks/<id>` por janela. Alimenta `op:"persistence"` do `topology.R` (a *interaction persistence network* do JEB).
13. **Recorte eco/clima como filtro:** materializar `data/recorte/` (ver `pesquisa/recorte-eco-clima.md`) — seed-list (Task Views Environmetrics+Spatial+Phylogenetics) + V₀/arestas CRAN. Vira filtro de corpus + vocabulário (popular `data/tag-hierarchy.json`, hoje quase vazio).
14. **Enriquecimento OpenAlex (`lib/oa-providers-impl.ts` → novo `lib/openalex.ts`):** usar `authorships`/ORCID/`referenced_works`/`cited_by_count` (hoje só p/ achar PDF). Habilita coautoria robusta (desambiguada) e um novo kind **`article-citation`** (dados já em `pdf_citations`). **Usar `mailto=allan.baptista@gmail.com`.**

## Bloco C — ERA (sub-projeto preditivo, separado)
15. Mantém-se em `c:\Users\allan\Documents\ERA\implementation`. Tarefa: **prever abandono/saúde de pacote** (features de rede do `topology.R` → AUC/F1 sobre arquivamentos do CRAN). Ajustes: `llm.py` Gemini→**Claude** (Anthropic SDK), implementar o `Sandbox` (hoje stub). Saída (melhor modelo + score) volta pro Rinco como **run FAIR**. É o marco "Relatório de Diagnóstico de Sustentabilidade".

## Bloco D — Fixes + roadmap + FAIR
16. **Fix:** `connectance` só existe no Plumber cloud → portar para `scripts/r/R/bipartite.R` local (paridade).
17. **Fix:** `article-keyword` cai no `else` de `_compute_metrics` e não recebe NODF/H2/modularidade → tratar o tipo keyword.
18. **Reorientar o `TODO.md`:** criar seção "Pesquisa — H1/H2/H3 + sustentabilidade" (hoje 0 ocorrências de robustez/small-world/Lehman/ODS). Sem isso, o foco de pesquisa se dilui nas features de produtividade.
19. **FAIR:** cada execução de `topology.R` passa por `lib/run-store.ts` (set.seed + SHA-256 + renv.lock) e entra no RO-Crate — já existe, só usar.

---

## Sequenciamento (amarrado ao cronograma da proposta)
| Período (proposta) | Marco | Blocos |
|---|---|---|
| **Mai–Jun/26** RSL/fundamentação | Relatório teórico | (já temos: mapa, hipóteses, métodos) + D18 (roadmap) |
| **Jul–Ago/26** Caracterização | Base de dados | B13 (recorte), B10/B11 (maintainers/revdeps), B14 (OpenAlex), A1–A6 |
| **Set–Out/26** Análise topológica | Artigo 1 submetido | A7–A9 (centralidades/modularidade/H2′/NODF), D16/D17 (fixes) |
| **Nov–Dez/26** Simulação de resiliência | Painel | A (`robustness`/`second.extinct`), B12 (snapshots) |
| **Jan–Fev/27** Análise evolutiva | Artigo 2 submetido | B12 (persistência/Lehman), C15 (ERA) |
| **Mar–Abr/27** Conclusão | Relatório pós-doc | C (diagnóstico), D19 (FAIR/RO-Crate) |

## Riscos / decisões em aberto
- **Persistência temporal (B12)** é a maior mudança de schema — decidir tabela nova vs versionamento de arquivo. É o que viabiliza H2 no estilo JEB.
- **Maintainers CRAN (B10)** definem a qualidade de H3 (influenciador) — sem isso, "autor" fica limitado aos autores dos artigos, não aos mantenedores dos pacotes.
- **Onde implementar:** sugiro um **git worktree/branch** no repo Rinco (`feat/topology-research`) para não misturar com a linha de produtividade.

## Como começar a transferência (quando você quiser)
1. Abrir o repo Rinco; criar branch `feat/topology-research`.
2. Bloco A primeiro (A1–A3): copiar `topology.R`, wrapper, testes → rodar `testthat` local/CI.
3. Validar `topology.R` com grafos sintéticos (instalar `igraph`/`bipartite`/`poweRlaw`).
4. Depois endpoint+runner+UI (A4–A9), então Bloco B.
