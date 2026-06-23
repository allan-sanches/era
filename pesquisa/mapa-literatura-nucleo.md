# Mapa de Literatura — Núcleo Conceitual

**Projeto:** Ecossistemas de software · serviços ecossistêmicos de software · o R como ecossistema (redes bibliométricas em ecologia/clima)
**Fase:** 1 — leitura do núcleo conceitual e mapeamento
**Data:** 2026-06-23
**Corpus-fonte:** `C:\Users\allan\OneDrive\Documentos\PosDoc-UniRio`
**Obras lidas em profundidade:** 11 únicas (12 arquivos; 2 eram o mesmo artigo)

> **Nota de duplicata:** `A_complex_network_analysis_of_the_Comprehensive_R_.pdf` e `R\2007.07820v1.pdf` são **o mesmo** preprint (Mora-Cantallops et al., 2020, arXiv:2007.07820) — fundidos numa ficha só. O `Evolution_and_prospects...` (smr.2270) é um **artigo-irmão distinto** do mesmo grupo (visão longitudinal/leis de Lehman).

---

## Camada 1 — O conceito de ecossistema de software

### Jansen, Finkelstein & Brinkkemper (2009) — `jansen2009.pdf` ⭐ SEMINAL
- **Citação:** Jansen, S., Finkelstein, A., & Brinkkemper, S. (2009). *A Sense of Community: A Research Agenda for Software Ecosystems*. ICSE'09 Companion, IEEE, 187–190.
- **Tipo:** teórico-conceitual (research agenda).
- **Definição-âncora (verbatim):** *"a set of businesses functioning as a unit and interacting with a shared market for software and services, together with the relationships among them"* — relações "underpinned by a common technological platform" via troca de informação, recursos e artefatos.
- **Conceitos:** 3 níveis de análise (software ecosystem / software supply network / software vendor); papéis orchestrator vs follower; SECO aberto vs fechado; "vibrance/saúde" do ecossistema.
- **Refs-chave (snowball):** Messerschmitt & Szyperski (2003, MIT Press); Brinkkemper et al. (2007); Cusumano (2008); Farbey & Finkelstein (1999).
- **Relevância:** definição-âncora da Camada 1; ponto de partida obrigatório.
- **Gancho:** pede explicitamente importar conceitos "from law, economics, and **biology**" → gancho direto para a Camada 2 (lente ecológica).

### Lima, Santos, Oliveira & Werner (2016) — `1-s2.0-S2352664516300190-main.pdf`
- **Citação:** Lima, T., Santos, R. P. dos, Oliveira, J., & Werner, C. (2016). *The importance of socio-technical resources for software ecosystems management*. J. Innovation in Digital Ecosystems, 3(2), 98–113.
- **Tipo:** empírico (2 surveys + correlação de Spearman) + conceitual.
- **Definição (verbatim):** *"a set of actors interacting among themselves and manipulating artifacts with the support of a common technology platform"*.
- **Conceitos:** rede **socio-técnica bipartida atores↔artefatos** (artefatos como "first-class citizens"); papéis Keystone/Dominator/Supplier/Developer/End-user (Manikas & Hansen).
- **Métodos:** Spearman entre 35 recursos (heatmap); GQM; comparação BPS Portal vs GitHub. *Não* calcula métricas de grafo.
- **Refs-chave (snowball):** **Manikas & Hansen (2013, JSS — SLR seminal)**; Manikas (2016, JSS); Bosch (2009, SPLC); Mens & Goeminne (2011); Santos & Werner (2012/2013).
- **Relevância:** reforça a definição e introduz a perspectiva **bipartida atores↔artefatos**, conceitualmente igual às redes autor↔artigo / artigo↔pacote do projeto. Grupo UNIRIO/UFRJ (R. P. dos Santos) — referência BR em SECO.

### Blanthorn, Caine & Navarro-López (2019) — `s41109-019-0193-5.pdf` ⭐ MÉTODO + ponte p/ Camada 3
- **Citação:** Blanthorn, O. A., Caine, C. M., & Navarro-López, E. M. (2019). *Evolution of communities of software: using tensor decompositions to compare software ecosystems*. Applied Network Science, 4:120.
- **Tipo:** empírico + método-ferramenta (~1 milhão de projetos).
- **Definição (verbatim):** *"extensive networks of interdependent software components... used and maintained by large communities"*; ecossistemas como *"complex socio-technical systems... a multilayer dynamic network"*.
- **Métodos:** redes de dependência **dirigidas** pacote↔pacote como **tensor temporal**; decomposição **CP/PARAFAC (APG-TF)**; comunidades dinâmicas; **AMI** p/ nº de comunidades; distribuições de grau (out power-law). Dados Libraries.io: npm, PyPI, **CRAN (R)**, Maven, etc.
- **Refs-chave (snowball):** **Decan, Mens & Grosjean (2018, EMSE)**; Kolda & Bader (2009, SIAM); Myers (2003, "Software systems as complex networks"); Savić et al. (2019, survey).
- **Relevância:** (1) exemplar de métricas de rede transferíveis ao igraph; (2) analisa **CRAN/R** achando comunidades de computação científica/estatística (Camada 3).
- **Gancho:** sugere acrescentar a **rede de coautoria** como camada → ponte para as redes autor↔artigo do projeto.

---

## Camada 2 — Serviços ecossistêmicos de software (lente ecológica)

### van Schothorst, Jansen & Lausberg (2025) — `J Software Evolu Process - 2025 - Schothorst...pdf` ⭐⭐ ÂNCORA DA CAMADA 2
- **Citação:** van Schothorst, C., Jansen, S., & Lausberg, L. (2025). *The Indispensable Role of Software Ecosystem Services*. J. Software: Evolution and Process, 37(2), e70002.
- **Tipo:** SLR (Kitchenham/PRISMA) + survey exploratório.
- **Definição (verbatim):** software ecosystem services = *"the conditions and processes through which software ecosystems create, provide, and sustain innovation and value creation via software"* (análogo a Daily et al. p/ serviços naturais).
- **Conceitos:** 4 categorias transpostas da ecologia — **Provisioning / Regulating / Cultural / Supporting**; monocultura/dominância como risco de sustentabilidade; framework TEEB de valoração.
- **Achado empírico:** 33 SES de 85 organizações; ~25% dos SES providos por <5% das empresas (Google/Microsoft/AWS/GitHub) → **relação bipartida organização↔serviço tratada só descritivamente = oportunidade do projeto formalizar como rede bipartida com métricas**.
- **Refs-chave (snowball):** Costanza et al. (2014); Daily (1997); **Moore (1993, HBR — "A New Ecology of Competition")**; Petrik & Herzwurm (2019); Kitchenham et al. (2009); Page et al. (2021, PRISMA).
- **Relevância:** peça central da Camada 2 — operacionaliza a analogia e dá taxonomia + dados prontos p/ rede bipartida.
- **Gancho:** o **R** pode ser lido como provedor de SES (CRAN=provisioning; R CMD check/políticas=regulating; comunidade/listas=cultural; devtools=supporting).

### Borrett & Lau (2014) — `r\Borrett_MethodsEcoEvo_2014.pdf` ⭐ PONTE METODOLÓGICA
- **Citação:** Borrett, S. R., & Lau, M. K. (2014). *enaR: An R package for Ecosystem Network Analysis*. Methods in Ecology and Evolution.
- **Tipo:** método-ferramenta (pacote R).
- **Conceitos:** *network ecology* = *"the study of ecological systems using network models... to characterize their structure, function and evolution"*; ENA como "macroscope"; escolas Ulanowicz (ascendency) vs Patten (environ).
- **Pacotes R de redes que cataloga (núcleo do projeto):** **`igraph`** (Csardi & Nepusz 2006), **`bipartite`** (Dormann, Gruber & Fründ 2008), `network`/`sna`/`statnet` (Butts), `vegan`, `Cheddar`, `limSolve`, `enaR`.
- **Métricas ENA:** TST, Finn Cycling Index, average path length, AMI, ascendency, connectance, link density, **betweenness/eigenvector/environ centralities**.
- **Refs-chave (snowball):** **Dormann et al. (2008, "Introducing the bipartite package")**; **Csardi & Nepusz (2006, igraph)**; Butts (2008a/b); **Borrett, Moody & Edelmann (2014, "The Rise of Network Ecology" — bibliometria/coautoria em ecologia de redes)**; Proulx, Promislow & Phillips (2005, TREE).
- **Relevância:** fonte que conecta os pacotes R declarados do projeto (igraph + bipartite) e fornece o vocabulário de métricas; também é um pacote R como produto do ecossistema R.

### Desjardins-Proulx, Poisot & Gravel (2019) — `fevo-07-00402.pdf` (relevância indireta)
- **Citação:** Desjardins-Proulx, P., Poisot, T., & Gravel, D. (2019). *Artificial Intelligence for Ecological and Evolutionary Synthesis*. Frontiers in Ecology and Evolution, 7:402.
- **Tipo:** teórico (Markov logic / programação probabilística) + case study tritrófico (Salix).
- **Relevância:** **limitada** — não trata de serviços ecossistêmicos nem de ecossistema de software. Útil só como (a) exemplo de redes ecológicas como objeto formal e (b) amostra do ecossistema de software científico em ecologia (aqui mais Julia/Python: Pyro, Turing.jl). *Candidato a sair do núcleo.*

---

## Camada 3 — O R como ecossistema de software

### German, Adams & Hassan (2013) — `The_Evolution_of_the_R_Software_Ecosystem.pdf` ⭐ SEMINAL DA CAMADA 3
- **Citação:** German, D. M., Adams, B., & Hassan, A. E. (2013). *The Evolution of the R Software Ecosystem*. CSMR'13, IEEE, 243–252.
- **Tipo:** empírico (mining software repositories).
- **Conceitos:** adota definição de Jansen; **core (Base+Recommended) vs halo (Popular+Contributed)**; "end-user programming ecosystem"; R = *"a flourishing ecosystem of user-contributed packages"*.
- **Dados/métodos:** espelho do `src` do CRAN (~16 GB); 80 versões do kernel (1997–2011); 2.927 pacotes; rede de dependências via campo `Requires`; listas R-help/R-devel (MailboxMiner). Métricas: nº de dependências (out) e dependentes (in). *Sem* centralidade/comunidades.
- **Refs-chave (snowball):** Jansen et al. (2009); **González-Barahona et al. (2009, "Macro-level software evolution: Debian")**; Messerschmitt & Szyperski (2003); German et al. (2007, WCRE); Bosch (2009).
- **Relevância:** fundação da Camada 3; método pioneiro da rede de dependências do CRAN.

### Plakidas, Schall & Zdun (2017) — `R\1-s2.0-S0164121217301371-main.pdf` ⭐⭐ TEMPLATE METODOLÓGICO DO PROJETO
- **Citação:** Plakidas, K., Schall, D., & Zdun, U. (2017). *Evolution of the R software ecosystem: Metrics, relationships, and their impact on qualities*. J. Systems and Software, 132, 119–146.
- **Tipo:** empírico (CRAN + Bioconductor, ~12.788 pacotes até 2015).
- **Conceitos:** metáfora **"food chain"** das dependências; **ecosystem health** (Iansiti & Levien): Productivity / Robustness / Niche Creation; atores "lone wolves / networkers / keystone".
- **MÉTODOS (decisivo):** constrói **explicitamente a rede de contribuição BIPARTIDA autor↔pacote** — *"The contribution network is a bipartite network, with the authors on the one side and the packages they contributed to on the other"* — + rede de dependências. Métricas: **PageRank, betweenness, closeness, modularity (Newman)**, clustering, transitive deps. **Ferramentas: GEPHI + R** (orddom, Kendall), OpenRefine, CLOC.
- **Refs-chave (snowball):** **Jansen (2014, "Measuring the health of OSS ecosystems")**; **Iansiti & Levien (2004)**; German et al. (2013); **Decan, Mens, Claes & Grosjean (2015, "On the development and distribution of R packages")**; Manikas & Hansen (2013).
- **Relevância:** **o modelo direto** — já faz a rede bipartida autor↔pacote com centralidades. Blueprint para a implementação igraph+bipartite do projeto.

### Mora-Cantallops, Sánchez-Alonso & García-Barriocanal (2020) — `A_complex_network_analysis...` = `2007.07820v1.pdf` ⭐ (fusão de duplicata)
- **Citação:** Mora-Cantallops, M., Sánchez-Alonso, S., & García-Barriocanal, E. (2020). *A complex network analysis of the Comprehensive R Archive Network (CRAN) package ecosystem*. Preprint (arXiv:2007.07820), submetido ao JSS.
- **Tipo:** empírico / método (complex network analysis).
- **Conceitos:** redes **scale-free** (in-degree = reusabilidade) e **small-world**; **vulnerabilidade (v)** = fração do ecossistema afetada por propagação via dependências; análise macro/micro/modular.
- **Dados/métodos:** 15.516 pacotes (CRAN 31/12/2019 + 148 Bioconductor) via pacote R **`pkgsearch`**; grafo dirigido (Imports+Depends), 4 variantes; comparação Erdős–Rényi. Métricas: distribuição de grau (γ), clustering, distância média, densidade, **degree centrality**, controllability (driver nodes), **comunidades via Louvain (modularidade ≈0,4; 17 comunidades)** + rotulagem por NLP (spaCy).
- **Refs-chave (snowball):** **Fortuna, Bonachela & Levin (2011, PNAS — "Evolution of a modular software network", ponte software↔ecologia)**; Šubelj & Bajec (2011/2012); Decan, Mens & Grosjean (2019, EMSE); **Korkmaz et al. (2018, "Modeling the impact of R packages using dependency and contributor networks")**; Newman (2006, PNAS); Liu, Slotine & Barabási (2011, Nature).
- **Relevância:** modelo metodológico de rede de dependências do CRAN; **identifica explicitamente uma subcomunidade de "ecological/biological data in environmental sciences" (vegan, ape...) + Bioconductor** → gancho direto p/ o recorte ecologia/clima.

### Mora-Cantallops, Sicilia, García-Barriocanal & Sánchez-Alonso (2020) — `Evolution_and_prospects_of_the_Comprehensive_R_Arc.pdf` (artigo-irmão)
- **Citação:** Mora-Cantallops, M., Sicilia, M.-A., García-Barriocanal, E., & Sánchez-Alonso, S. (2020). *Evolution and prospects of the Comprehensive R Archive Network (CRAN) package ecosystem*. J. Software: Evolution and Process, 32, e2270.
- **Tipo:** empírico longitudinal (20 anos) sob as **leis de Lehman** (I, II, VI, VII).
- **Conceitos:** estrutura OSS "onion-like"; **P-impact index**; comparação explícita ecossistema de software ↔ natural — *"Various researchers have compared software ecosystems with natural ecosystems as they also grow and evolve"*.
- **Dados/métodos:** 15.368 pacotes / 91.321 releases (CRAN até 2019) via `pkgsearch`; séries temporais; ARIMA (prevê ~1.500 releases/mês até 2024); Dickey-Fuller; razão deps transitivas/diretas (R²=0,993); crescimento super-linear (~800 pacotes/ano).
- **Refs-chave (snowball):** Lehman (1996); Herraiz et al. (2013, ACM CSUR); Decan, Mens & Grosjean (2018/2019); **Mens, Claes & Grosjean (2014, "ECOS: Ecological studies of OSS ecosystems")**; **Zanella & Liu (2020, "A social network perspective on the success of OSS: the case of R packages", HICSS)**.
- **Relevância:** dimensão temporal/evolutiva da Camada 3 (complementa a foto estática da rede); reforça a analogia ecológica.

---

## Apoio — Research Software Engineering

### Katz, Carver, Chue Hong, Mundt & Venters (2025) — `RSE\RSE-SWEBOK.pdf`
- **Citação:** Katz, D. S., Carver, J. C., Chue Hong, N. P., Mundt, M. R., & Venters, C. C. (2025). *Research Software Engineering: A SWEBOK Specialism?* IEEE SWEBOK Summit 2025 (ICSE).
- **Tipo:** position paper.
- **Definição (verbatim):** *"Research software is software that was created during the research process or for a research purpose in support of research in any scholarly discipline."*
- **Conceitos:** distingue-se por complexidade de domínio, incerteza dos resultados e tipo de stakeholders; criado por *domain experts/end-user developers*; RSEng como movimento (2012, 10.000+ RSEs).
- **Refs-chave (snowball):** **Gruenpeter et al. (2021, "Defining research software: a controversial discussion")**; Cohen et al. (2021, "The four pillars of research software engineering"); van Werkhoven et al. (2018).
- **Relevância:** define autoritativamente "research software"/RSE — fundamenta por que pacotes R científicos (ecologia/clima) merecem tratamento próprio.

---

## Síntese por camada

**Camada 1 (conceito).** O campo tem uma definição-âncora estável (Jansen 2009) e uma SLR de referência (Manikas & Hansen 2013). Duas leituras coexistem: a **socio-técnica/de negócios** (atores + plataforma + mercado; Jansen, Lima/Santos) e a **técnica/de redes** (ecossistema = rede de dependências entre artefatos; Blanthorn, Decan). Para o projeto, a leitura técnica-de-redes é a operacionalizável — e já vem com a noção de rede **bipartida** (atores↔artefatos) que será reaproveitada.

**Camada 2 (serviços ecossistêmicos).** Schothorst et al. (2025) é a peça que transpõe formalmente *ecosystem services* da ecologia para software (4 categorias: provisioning/regulating/cultural/supporting) e expõe **dominância/monocultura** como risco. A analogia ecológica não é decorativa: ela já aparece embutida na Camada 3 (food chain em Plakidas; "ECOS: Ecological studies" em Mens/Claes/Grosjean; Fortuna et al. PNAS). Borrett & Lau (2014) fornece a **ponte metodológica concreta** — é o elo que justifica usar `bipartite`/`igraph` (ferramentas de redes ecológicas) sobre dados de software.

**Camada 3 (R como ecossistema).** Linhagem clara: **German 2013** (fundação, core/halo, dependências) → **Plakidas 2017** (rede **bipartida autor↔pacote** + saúde do ecossistema + centralidades, em GEPHI/R) → **Mora-Cantallops 2020** (rede de dependências completa, scale-free/small-world, comunidades Louvain, com subcomunidade ecológica/ambiental explícita) + artigo-irmão longitudinal (leis de Lehman, ARIMA). **O projeto se posiciona naturalmente como extensão de Plakidas/Mora-Cantallops**, mas (a) com recorte temático ecologia/clima e (b) acrescentando a rede **artigo↔pacote** (uso em publicações), ainda inédita nesse conjunto.

---

## Cânone recorrente — sementes de snowballing (priorizadas por frequência)

Referências que apareceram em **3+** dos artigos lidos = núcleo a buscar primeiro (OpenAlex/Crossref):

1. **Jansen, Finkelstein & Brinkkemper (2009)** — definição-âncora *(lido)*.
2. **German, Adams & Hassan (2013)** — fundação Camada 3 *(lido)*.
3. **Manikas & Hansen (2013)** — SLR seminal de SECO *(buscar)*.
4. **Decan, Mens & Grosjean (2018/2019)** — comparação de redes de dependência em 7 ecossistemas *(buscar)*.
5. **Messerschmitt & Szyperski (2003)** — livro-fonte do termo *(buscar)*.
6. **Bosch (2009)** — "From software product lines to software ecosystems" *(buscar)*.
7. **Mens, Claes & Grosjean (2014)** — "ECOS: Ecological studies of OSS ecosystems" *(buscar — central p/ a analogia)*.
8. **Fortuna, Bonachela & Levin (2011, PNAS)** — "Evolution of a modular software network" *(buscar — ponte software↔ecologia)*.

**Específicas de método/redes (alta prioridade p/ implementação):**
- Csardi & Nepusz (2006, **igraph**); Dormann, Gruber & Fründ (2008, **bipartite**).
- Korkmaz et al. (2018) — **dependency + contributor networks de pacotes R** (mais próximo do alvo).
- Zanella & Liu (2020) — social network dos pacotes R.
- Jansen (2014) + Iansiti & Levien (2004) — **medição de saúde** de ecossistemas.
- Decan, Mens, Claes & Grosjean (2015) — desenvolvimento/distribuição de pacotes R.

**Específicas da analogia ecológica:** Moore (1993, HBR); Daily (1997); Costanza et al. (2014); Borrett, Moody & Edelmann (2014, coautoria em ecologia de redes).

**Específicas de research software:** Gruenpeter et al. (2021, "Defining research software"); Cohen et al. (2021, "four pillars of RSE").

---

## Blueprint metodológico que emerge

O projeto pode se montar como **extensão direta de Plakidas (2017) + Mora-Cantallops (2020)**, com a lente de **Borrett/Dormann (bipartite ecológico)**:

| Rede | Nós | Construção | Métricas (igraph) | Métricas ecológicas (bipartite) |
|------|-----|-----------|-------------------|----------------------------------|
| autor↔artigo | autores, artigos | OpenAlex (authorships) | grau, PageRank, betweenness; projeção → coautoria; comunidades (Louvain/Leiden) | nestedness, modularidade, H2′ |
| artigo↔pacote R | artigos, pacotes | menções de software (CZI/SoMeSci) ou mineração | grau (pacote = reusabilidade), centralidade | nestedness, especialização |
| pacote↔pacote | pacotes | CRAN `pkgsearch` (Imports+Depends) | scale-free, Louvain, vulnerabilidade | — |

**Lacuna inédita que o projeto preenche:** a rede **artigo↔pacote R** com recorte **ecologia/clima** — nenhum dos artigos lidos a constrói (eles param na rede de dependências e na bipartida autor↔pacote).

---

## Próximos passos
1. **Snowballing** das sementes acima via OpenAlex/Crossref (priorizar itens 3–8 + método).
2. Decidir sobre os ~49 PDFs restantes do corpus (leitura completa ou alvo nas lacunas).
3. Iniciar coleta de dados ecologia/clima (OpenAlex) para as redes.
