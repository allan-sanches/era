# Spec — módulo `topology.R` (Ciência de Redes para H1/H2/H3)

**Objetivo:** preencher a lacuna analítica do Rinco — centralidades, small-world, ataque/robustez e persistência temporal — reaproveitando `igraph` + `bipartite` (já instalados) e o pipeline de runs/seed/FAIR existente. Código-esboço: [topology.R](topology.R).
**Data:** 2026-06-23 · **Status:** rascunho para validar em R e depois transferir ao repo Rinco.

## Métrica → hipótese

| `op` | Função | Saídas | Hipótese |
|---|---|---|---|
| `robustness` | `topology_robustness_process` | density, assortatividade, clustering global, avg path length, **small-world σ**, **power-law (α, xmin)**, componentes/giant, articulation points, **curva de ataque dirigido vs aleatório + robustez R** | **H1** |
| `centrality` | `topology_centrality_process` | degree, strength, **betweenness, closeness, eigenvector, PageRank**; **influencer_score** (proxy Farias) + flag top-quantil; (bipartido) **extinção secundária** dirigida vs aleatória (`second.extinct`/`robustness`) | **H3** (e centralidades p/ H2) |
| `persistence` | `topology_persistence_process` | matriz de **persistência** (nº de janelas com interação) + connectance/NODF/H2′/modularidade — o método *interaction persistence network* do JEB 2022 | **H2** |
| `congruence` | `topology_congruence_process` | módulos técnicos (deps) × sociais (coautoria); **NMI** e **Adjusted Rand** entre as partições | **H2** |

## Contrato de I/O (JSON via stdin/stdout — igual ao `bipartite.R`)
```jsonc
// entrada (stdin)
{ "op": "robustness",
  "graph": { "nodes": [{"id","label","type"}], "edges": [{"source","target","weight"}] },
  "opts": { "directed": true, "typeA": "author", "typeB": "rpackage", "influencer_quantile": 0.9 } }
// persistence: { "op":"persistence", "snapshots":[graph, graph, ...], "opts":{typeA,typeB} }
// congruence:  { "op":"congruence", "tech":graph, "social":graph }
```
Saída: objeto JSON (ver tabela). Erros voltam como `{ "error": "...", "op": "..." }` (não derruba o processo).

## Decisões de método (defensáveis)
- **Small-world** por σ de Humphries & Gurney (vs Erdős–Rényi de mesmo n,m, 20 réplicas, `set.seed(42)`).
- **Power-law** preferindo `poweRlaw` (Clauset et al. — KS + xmin); fallback `igraph::fit_power_law`.
- **Robustez (H1)** = área sob a curva LCC×fração-removida (Schneider et al. 2011); ataque por grau vs aleatório.
- **Influenciador (H3)** = z(degree)+z(strength)+z(betweenness), corte no quantil 0.90 — **proxy operacional** das características de Farias et al. 2019 (participação por código + valor/impacto + ponte); a tradução é declarada explicitamente (o paper é survey, não dá threshold).
- **Extinção secundária (H3)** via `bipartite::second.extinct(participant="lower", method="external")` removendo autores em ordem de influência → mede pacotes "órfãos"; compara com remoção aleatória. É o análogo ecológico direto de "saída de influenciador fragmenta a rede".
- **Persistência (H2)** = matriz onde célula = nº de janelas temporais com interação (idêntico ao JEB); métricas via `bipartite` (NODF/H2′/Beckett).
- **Congruência (H2)** = NMI/ARI entre comunidades técnicas e sociais sobre os nós comuns.

## Integração no Rinco (quando transferir)
1. Criar `scripts/r/R/topology.R` (este arquivo) + wrapper `scripts/r/topology.R` (`source` + `topology_main()`), espelhando `bipartite.R`.
2. Endpoint Plumber `POST /topology` em `r-api/plumber.R` (mesmo padrão de `/graph`); adicionar `poweRlaw` ao `r-api/Dockerfile`.
3. `lib/r-engine.ts` / `lib/r-cloud.ts`: novo runner `runRTopologyEngine` (cloud→local→indisponível), reusando o fallback.
4. Estender `query_network` (MCP) para expor centralidades/robustez por nó da rede já persistida.
5. UI: aba "Topologia" em `/redes/[id]` (σ small-world, curva de ataque, ranking de influenciadores, NMI). Herda runs/seed/FAIR de graça.

## Fixes pequenos detectados no Rinco (aproveitar a passagem)
- `connectance` existe só no Plumber cloud (`r-api/plumber.R`), não no `scripts/r/R/bipartite.R` local → padronizar.
- `article-keyword` cai no `else` do `_compute_metrics` e não recebe NODF/H2/modularidade → tratar o tipo keyword.

## Validação (próximo passo)
- Rodar `topology.R` com grafos sintéticos (um bipartido autor↔pacote pequeno + um de dependências) e conferir saídas.
- Conferência de nomes/assinaturas em R: `second.extinct`/`robustness` (convenção lower/higher), `compare(method=...)`, `fit_power_law` (deprecação — preferir `poweRlaw`).
- Depois: alimentar com a sub-rede eco/clima real do CRAN.
