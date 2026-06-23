# Recorte reprodutível: sub-rede Ecologia/Clima do ecossistema R

**Objetivo:** definir, de forma reprodutível e defensável, QUAIS pacotes R e QUAIS artigos compõem a sub-rede eco/clima — o universo de nós das redes do pós-doc (pacote↔pacote, autor↔pacote, artigo↔pacote).
**Data:** 2026-06-23 · **Fontes ancoradas:** CRAN Task Views + OpenAlex.

---

## 1) Universo de PACOTES (lado CRAN)

### 1.1 Task View primária — `Environmetrics` ("Ecological and Environmental Data")
Fonte autoritativa: <https://cran.r-project.org/web/views/Environmetrics.html>. Seções: General; Modelling species responses; Tree-based models; Ordination; Model-based multivariate; Dissimilarity; Cluster analysis; Ecological theory; Population dynamics; Environmental time series; Spatial; Extreme values; **Phylogenetics**; Soil science; **Hydrology/Oceanography**; **Climatology**; Palaeoecology; Other.

- **Núcleo (core, declarado):** `ade4, cluster, labdsv, MASS, mgcv, vegan`.
- **Membros (snapshot 2026-06-23):** ade4, amap, analogue, aod, ape, aqp, bBreeze, BiodiversityR, biogrowth, boral, boussinesq, CircStats, circular, cluster, cocorresp, ctv, Distance, dsm, dyn, dynlm, e1071, earth, ecoCopula, ecodist, EnvStats, equivalence, evd, evdbayes, evir, extRemes, FD, flexmix, forecast, fso, gam, gamair, gjam, gllvm, glmmTMB, Hmsc, ipred, ismev, labdsv, lme4, MASS, maptree, marked, mclust, mda, mefa, metacom, mgcv, mrds, mvabund, mvgam, nlme, nsRFA, oce, openair, ouch, party, pastecs, pgirmess, PMCMRplus, popbio, prabclus, pscl, pvclust, qualV, quantreg, quantregGrowth, R2jags, randomForest, Rbeast, Rcapture, rioja, RMark, RMAWGEN, rpart, rtop, seacarb, seas, secr, segmented, sensitivity, simecol, singleRcapture, siplab, sjSDM, soiltexture, spOccupancy, StreamMetabolism, strucchange, surveillance, TMB, tseries, unmarked, untb, VGAM, vegan, zoo.

### 1.2 Task Views complementares (capturam spatial/phylo/clima que extrapolam Environmetrics)
- **`Spatial`** (dados espaciais — sf, terra, raster, sp, spdep, gstat...) → infra de dados eco/clima.
- **`Phylogenetics`** (ape, phytools, picante, geiger...) → ecologia evolutiva.
- **Clima** (sem Task View dedicada): incluir explicitamente `ncdf4, climate, RMAWGEN, seas, openair, Rbeast, daymetr, rnoaa` (+ seção Climatology do Environmetrics).

### 1.3 Regra de construção da sub-rede (reprodutível)
1. **V₀** = união dos membros das Task Views {Environmetrics, Spatial, Phylogenetics} + lista-clima de 1.2. (Obter via pacote `ctv::ctv()` ou parse das páginas — registrar versões/data.)
2. **Arestas** = dependências CRAN `Depends`+`Imports`+`LinkingTo` entre nós de V₀ (rede dirigida), via `tools::CRAN_package_db()` ou `available.packages()` — snapshot datado.
3. **Expansão opcional (1 salto)**: incluir reverse-dependencies de V₀ (pacotes que *usam* a sub-rede) para capturar "consumidores"; marcar como `halo` vs `core` (à la German 2013).
4. **Registrar**: data do snapshot CRAN, versão do R, versões dos Task Views (são versionados).

### 1.4 Validação cruzada
Conferir a sub-rede contra a **comunidade Louvain "ecological/biological data in environmental sciences"** isolada por Mora-Cantallops et al. (2020) — sobreposição esperada alta (vegan, ape, etc.).

---

## 2) Corpus de ARTIGOS (lado OpenAlex)

### 2.1 Filtro temático (identificadores OpenAlex confirmados)
- Conceitos (legado, ainda filtráveis): **Ecology = `C18903297`** (L1) e **Climate change = `C132651083`** (L2).
- Hierarquia (topics): field **Environmental Science** → subfield **Ecology** (topics T10199, T10089, T10005...).
- **Filtro base (OR via `|`):** `https://api.openalex.org/works?filter=concepts.id:C18903297|C132651083` (+ `from_publication_date`, `type:article`). Alternativa mais precisa: `primary_topic.subfield.id:<Ecology>`.

### 2.2 Critério "usa R" (o passo que define a relevância)
OpenAlex NÃO marca software. "Usa R" vem de:
- (a) **menção de software no texto** — extrator do Rinco (regex + CRAN) sobre os PDFs do corpus, ou
- (b) datasets de menções: **CZI Software Mentions**, **SoMeSci**, **softcite** (filtrados ao corpus eco/clima).
→ Decisão: começar por (a) no corpus do Zotero/OpenAlex; validar recall contra (b).

### 2.3 Âncora por periódicos (alta densidade de uso de R em eco/clima)
Methods in Ecology and Evolution, Ecology, Ecology Letters, Journal of Ecology, Journal of Animal Ecology, Global Change Biology, Ecography, Diversity and Distributions, Oikos, Functional Ecology. (Restringir por `primary_location.source.id` no OpenAlex; útil como seed e como validação.)

---

## 3) Camada artigo↔pacote (o diferencial inédito)
Para cada artigo do corpus (2.1–2.3): extrair os pacotes R citados (Rinco `extract-r-packages` / `detect-r-packages.R`) e ligar ao universo de pacotes (1). Resultado = matriz bipartida **artigo×pacote** restrita a eco/clima → entra no `bipartite`/`topology.R` (persistência, NODF, H2′, modularidade).

---

## 4) Saídas reprodutíveis a registrar
- `data/recorte/cran-ecoclima-<data>.json` — V₀ + arestas (snapshot CRAN).
- `data/recorte/openalex-ecoclima-<data>.json` — IDs dos works do corpus + metadados.
- `data/recorte/criterio.md` — esta definição (versão congelada por execução, p/ FAIR/REPRO).

## 5) Próximos
- Resolver IDs de subfield/field do OpenAlex (Ecology / Environmental Science) p/ filtro alternativo aos conceitos.
- Quando instalar `igraph`/`bipartite`: materializar V₀ + arestas e rodar `topology.R`.
- Triar o snowball (fontes) por H1/H2/H3 usando este recorte como foco.
