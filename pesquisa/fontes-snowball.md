# Snowballing — Fontes ancoradas e candidatas (OpenAlex)

**Fase:** 2 — snowballing
**Data:** 2026-06-23
**Fonte:** OpenAlex API (polite pool). **⚠️ Em buscas futuras usar `mailto=allan.baptista@gmail.com`.**

> ⚠️ **Qualidade de dados:** OpenAlex às vezes fragmenta um mesmo trabalho em IDs distintos (preprint vs. versão de revista), o que subestima `cited_by_count` (ex.: Decan/Mens/Grosjean apareceu com apenas 10 citações). Deduplicar/mesclar registros na coleta real.

---

## 1) Cânone ancorado (refs recorrentes do núcleo, localizadas)

| Ref | Ano | Citações | OpenAlex ID | DOI | Venue |
|-----|-----|----------|-------------|-----|-------|
| Csardi & Nepusz — **igraph** | 2006 | 10448 | W229097380 | — | (método) |
| Costanza et al. — global value of ecosystem services | 2014 | 6111 | W2130509491 | 10.1016/j.gloenvcha.2014.04.002 | Global Env. Change |
| Moore — Predators and prey: a new ecology of competition | 1993 | 1716 | W1531906443 | — | HBR |
| Dormann et al. — **bipartite** package | 2008 | 1494 | W2143330935 | — | R News |
| Iansiti & Levien — Strategy as ecology | 2004 | 959 | W1489597749 | — | HBR |
| Bosch — From SPL to software ecosystems | 2009 | 473 | W2110986222 | 10.5555/1753235.1753251 | SPLC |
| Manikas & Hansen — SLR de SECO | 2013 | 456 | W2122041620 | 10.1016/j.jss.2012.12.026 | JSS |
| Messerschmitt & Szyperski — Software Ecosystem (livro) | 2003 | 375 | W1579363409 | — | MIT Press |
| Jansen — Measuring the health of OSS ecosystems | 2014 | 165 | W1972475286 | 10.1016/j.infsof.2014.04.006 | Inf. Softw. Technol. |
| Fortuna/Bonachela/Levin — Evolution of a modular software network | 2011 | 55 | W2017303659 | 10.1073/pnas.1115960108 | PNAS |
| Cohen et al. — Four pillars of RSE | 2020 | 46 | W3004765025 | 10.1109/ms.2020.2973362 | IEEE Software |
| Gruenpeter et al. — Defining Research Software | 2021 | 33 | W4200584544 | 10.5281/zenodo.5504016 | Zenodo |
| Mens/Claes/Grosjean — **ECOS** | 2014 | 30 | W2088683876 | 10.1109/csmr-wcre.2014.6747205 | CSMR-WCRE |
| Decan et al. — On the development and distribution of R packages | 2015 | 28 | W2071957586 | 10.1145/2797433.2797476 | ECSAW |
| Korkmaz et al. — R dependency + contributor networks | 2018 | 10 | W2898186065 | 10.1109/asonam.2018.8508255 | ASONAM |
| Decan/Mens/Grosjean — 7 packaging ecosystems (subcontado) | 2018 | 10* | W2766195476 | 10.1007/s10664-017-9589-y | EMSE |
| Zanella & Liu — social network success OSS: R packages | 2020 | 5 | W3005131303 | 10.24251/hicss.2020.058 | HICSS |

Âncoras já lidas (IDs): German 2013 = W2047794235 · Plakidas 2017 = W2727287769 · Mora-Cantallops 2020 (CNA) = W3042971286.

---

## 2) Candidatos NOVOS (forward citations dos âncoras do R) — a triar

Ordenados por citações; "citado por" = qual âncora os trouxe. **Negrito = alta prioridade (R/redes/saúde).**

| Ano | Cit | Citado por | Título |
|-----|-----|-----------|--------|
| 2017 | 335 | German2013 | Do developers update their library dependencies? |
| 2016 | 255 | German2013 | **Revisiting software ecosystems Research: A longitudinal literature study** (Manikas 2016) |
| 2014 | 202 | German2013 | How social Q&A sites are changing knowledge sharing in OSS communities |
| 2017 | 161 | German2013 | **Structure and Evolution of Package Dependency Networks** |
| 2016 | 158 | German2013 | A look at the dynamics of the JavaScript package ecosystem |
| 2017 | 147 | German2013 | Why do developers use trivial packages? (npm) |
| 2014 | 135 | German2013 | How the Apache community upgrades dependencies |
| 2017 | 106 | German2013 | **Open source software ecosystems: A Systematic mapping** |
| 2013 | 96  | German2013 | The Evolution of Project Inter-dependencies in a SECO: Apache |
| 2019 | 89  | German2013 | Small World with High Risks: Security Threats in the npm Ecosystem |
| 2019 | 81  | German2013 | The Robot Operating System: Package reuse and community dynamics |
| 2022 | 22  | Plakidas2017 | **Software Ecosystems Now and in the Future: A Definition, SLR, and Integration...** |
| 2022 | 25  | MoraCant2020CNA | **Self-admitted technical debt in R: detection and causes** |
| 2021 | 19  | Plakidas2017 | **Technical Debt in the Peer-Review Documentation of R Packages: a rOpenSci Case Study** |
| 2022 | 17  | Plakidas2017 | **How to characterize the health of an OSS project? A snowball literature review** |
| 2020 | 14  | Plakidas2017 | **Community detection in software ecosystem by evaluating developer cooperation** |
| 2019 | 13  | Korkmaz2018 | **Modeling the impact of Python and R packages using dependency and contributor networks** |
| 2024 | 13  | Korkmaz2018 | From GitHub to GDP: measuring open source software innovation |
| 2021 | 11  | Plakidas2017, Korkmaz2018 | **Software Engineering and R Programming: A Call for Research** |
| 2024 | 8   | Plakidas2017 | **A Systematic Mapping of Health, Quality, Evolution, Simulation and Modeling in SECOs** |
| 2022 | 7   | MoraCant2020CNA | ***Pkgndep*: a tool for analyzing dependency heaviness of R packages** |
| 2023 | 14  | MoraCant2020CNA | Packaging cost-effectiveness models in R (tutorial) |

> Possível mismatch a verificar: "Mechanistic forecasts of species responses to climate change: biophysical ecology" (2022) apareceu como citando Plakidas2017 — confirmar (pode ser artefato de grafo de citação).

**Triagem sugerida (núcleo R/redes/saúde):** Manikas 2016; Structure & Evolution of Package Dependency Networks; OSS ecosystems systematic mapping; Software Ecosystems Now and in the Future (SLR); Self-admitted technical debt in R; rOpenSci peer-review tech debt; How to characterize health of OSS project; Modeling impact of Python and R packages (Korkmaz follow-up); Software Engineering and R Programming: A Call for Research; Systematic Mapping of Health/Quality in SECOs; Pkgndep.

---

## Próximo
- Re-rodar com `mailto=allan.baptista@gmail.com`; capturar OAID/DOI/venue dos candidatos priorizados.
- Alinhar a triagem às **hipóteses** do rascunho do usuário (ver abaixo, a integrar).
