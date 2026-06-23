# Avaliação do Rinco (gerenciador-posdoc) como plataforma do pós-doc

**Repo:** `C:\Users\allan\Documents\UNIRIO\gerenciador-posdoc` → `github.com/allan-sanches/rinco` (em produção em rinco.vercel.app).
**Data:** 2026-06-23

## O que é
"Rinco" — gerenciador acadêmico de pós-doc. Pipeline: **Zotero → tabela viva → grafos bipartidos (R) → editor Quarto → score FAIR → GitHub + PDF**. Stack: Next.js 16 + React 19 + TS estrito; Postgres/Neon via Drizzle (20 tabelas); motor R híbrido (cloud Plumber@HuggingFace → Rscript local → JS); CI + testes (vitest ~364 casos JS, testthat 128 casos em matriz R 4.3/4.4/4.5); FAIR/RO-Crate/Zenodo/OSF.

## Veredito curto
**Sim — o que ele usa faz total sentido, e é a plataforma ideal.** O stack (R + `igraph` + `bipartite`, com as MESMAS funções do seu artigo JEB), os grafos bipartidos e a infra FAIR/reprodutibilidade são exatamente o que o pós-doc precisa — e é um adianto enorme. **MAS** hoje o Rinco é um **coletor/gestor + FAIR**; o **núcleo analítico de Ciência de Redes das 3 hipóteses ainda não existe**. Ou seja: ele **não compete** com a pesquisa, ele **hospeda** — e o trabalho de pós-doc é justamente construir a camada analítica que falta.

## O que JÁ está pronto (e certo)
- **Motor R usa `bipartite` de verdade:** `computeModules(method="Beckett")` (modularidade), `networklevel(index="weighted NODF")` (nestedness), `networklevel(index="H2")` (H2′), `igraph::edge_density`. → os MESMOS índices do seu JEB 2022. (`scripts/r/R/bipartite.R`)
- **5 tipos de grafo:** `author-author` (coautoria), `author-article`, **`article-rpackage` (a camada artigo↔pacote — implementada ponta-a-ponta!)**, `article-keyword`, `package-dependency` (deps CRAN, depth 1–3 via `available.packages()`).
- **Extração artigo→pacote:** regex (library/require/`::`/aspas) + cross-match CRAN/Bioc (`lib/mcp/tools/extract-r-packages.ts` + `scripts/r/R/detect-r-packages.R`); persistida em `articles.rPackages`. Baseline rule-based; evolução p/ NER (SciBERT-Software) documentada em `extraindo dados.md`.
- **Reprodutibilidade classe-alta:** runs com `set.seed` capturado + SHA-256 do script + `renv.lock` + diff entre runs; layout FR com `set.seed(42)`.
- **FAIR real:** scorecard F/A/I/R, RO-Crate 1.1, CITATION.cff, export Zenodo/OSF, export **GraphML/GEXF** (Gephi/igraph/NetworkX). → cobre o eixo FAIR/Agenda 2030 (ODS 9/17).
- **Maturidade de produção:** multitenant, CI com schema-drift, deploy Vercel+Neon+HF.

## Lacunas = o trabalho de pesquisa (mapeado às hipóteses)

| Lacuna no Rinco hoje | Hipótese | O que construir (encaixa em…) |
|---|---|---|
| Sem centralidades (betweenness/closeness/eigenvector/degree centrality) | H3 | novo módulo R `igraph` sobre projeções; estende `query_network` |
| Sem small-world (transitivity, avg path length, vs random/lattice) | H1 | `igraph::transitivity`, `mean_distance`, comparação Erdős–Rényi |
| Sem simulação de remoção de nós / ataque / percolação | **H1 e H3** | rotina de ataque dirigido vs aleatório; `bipartite::second.extinct`/`robustness`; `components`/`articulation_points` |
| Sem dimensão temporal / persistência de rede | **H2** | séries de snapshots + janelas + diff = a sua *interaction persistence network* (JEB) |
| Sem evolução longitudinal de software (releases) | Lehman | snapshots do CRAN no tempo |
| `connectance` só no Plumber cloud, não no `bipartite.R` local | H1/H2 | (fix simples) padronizar local↔cloud |
| `article-keyword` não recebe métricas bipartidas (bug de roteamento de tipo) | — | (fix) tratar tipo keyword no `_compute_metrics` |
| Sem recorte temático eco/clima (tag-hierarchy quase vazio; Bioc enviesado p/ genômica) | todas | vocabulário + seed-list eco/clima (CRAN Task Views Environmetrics/Spatial) |
| OpenAlex subutilizado (só p/ achar PDF OA); coautoria por slug de string (frágil a homônimos) | H2/H3 | usar authorships/ORCID/citações do OpenAlex; grafo artigo↔artigo (dados já em `pdf_citations`) |

## Risco a vigiar
O `TODO.md` (168KB) é dominado por features de **produtividade** (fichamento, flashcards, pomodoro, mapas mentais). Grep por robustez/small-world/keystone/Lehman/centralidade/ODS → **zero** ocorrências. **As 3 hipóteses não estão no roadmap.** Risco: o app puxar o pós-doc para "ferramenta de produtividade" em vez de "instrumento de pesquisa". → **reorientar explicitamente o roadmap para H1/H2/H3.**

## Como o conhecimento daqui se transfere para lá (plano, ao final)
1. **Módulo analítico novo em R** (`scripts/r/R/topology.R` + endpoint Plumber + `query_network`): centralidades, small-world, ataque/robustez, persistência temporal. Herda de graça runs/seed/FAIR/export.
2. **Recorte eco/clima** como filtro de corpus (Task Views + seed-list) — vira config/vocabulário.
3. **Enriquecimento OpenAlex** (authorships/ORCID/citações) para autor↔artigo e coautoria robusta.
4. **ERA** entra como gerador/otimizador do modelo preditivo de saúde/abandono de pacote, consumindo as features de rede do módulo novo.
5. Reescrever a seção de roadmap do TODO em torno de H1/H2/H3 + sustentabilidade/Lehman.
