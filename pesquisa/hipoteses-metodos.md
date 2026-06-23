# Hipóteses → Métodos → Operacionalização → ERA

**Projeto (pós-doc UNIRIO):** *Como a sub-rede de ecologia e clima no R se comporta e como o Research Software Engineer (RSE) atua como "espécie-chave" para garantir os Serviços Ecossistêmicos de Software (SES).*
**Base:** Felderer et al. 2025 (RSE Research) + van Schothorst et al. 2025 (SES); R/CRAN como ecossistema de software científico (sistema adaptativo complexo).
**Data:** 2026-06-23

## Tese em uma frase
A crise de reprodutibilidade tem raiz sociotécnica: pacotes-hub abandonados geram **obsolescência e falhas em cascata**; o RSE atua como **espécie-chave** cuja presença/saída determina a integridade dos SES da sub-rede R-ecologia/clima.

---

## As 3 hipóteses, operacionalizadas

### H1 — Robustez topológica
**Pergunta:** a rede é "mundo pequeno" com alta dependência de hubs?
- **Rede:** pacote↔pacote (dependências), recortada à sub-comunidade **ecologia/clima** do CRAN.
- **Dados/construção:** `tools::CRAN_package_db()` / `pkgsearch` → campos `Imports`+`Depends`+`LinkingTo`. Recorte da sub-rede via (a) **CRAN Task Views** (Environmetrics, Spatial, Phylogenetics, ...), (b) seed-list ecológica (vegan, ape, raster, terra, sf, dismo, BIOMOD2...) + vizinhança, ou (c) comunidade Louvain ecológica já isolada por **Mora-Cantallops 2020**.
- **Métricas (igraph):** clustering C, average path length L (σ small-world vs Erdős–Rényi), ajuste power-law do grau (scale-free), densidade, **conectância**, **modularidade (Louvain/Leiden)**.
- **Teste:** simulação de **ataque dirigido** (remoção de nós por grau decrescente) vs **falhas aleatórias** → encolhimento do componente gigante / eficiência da rede (assinatura *robust-yet-fragile* de redes scale-free).
- **Lit.:** Mora-Cantallops 2020 (CNA), Fortuna et al. 2011 (PNAS), tolerância a ataques (Albert–Barabási).

### H2 — Congruência sociotécnica e sustentabilidade
**Pergunta:** a modularidade **técnica** reflete a colaboração **social**?
- **Redes:** (a) técnica = pacote↔pacote (deps); (b) social = **autor↔pacote bipartida** → projeção co-autoria/co-manutenção.
- **Dados/construção:** autor↔pacote via `Authors@R`/`Maintainer` do CRAN (+ GitHub mirror para contribuições); artigos via OpenAlex authorships.
- **Métricas:** comunidades em ambas as redes; **congruência** = NMI/AMI entre as partições técnica e social (socio-technical congruence, Cataldo). `bipartite`: **modularidade** (`computeModules`/DIRTLPAwb+), **nestedness** (NODF), **especialização H2′**. Persistência temporal das interações (MSR).
- **Teste:** alinhamento módulos técnicos ↔ sociais; quanto a estrutura social "explica" a técnica.
- **Lit.:** Plakidas 2017 (bipartida autor↔pacote + comunidades), Lima et al. 2016 (rede sociotécnica), Borrett/Dormann (índices bipartidos ecológicos).

### H3 — RSE como garantia de reprodutibilidade ("espécie-chave")
**Pergunta:** a **saída de influenciadores** fragmenta a rede de pacotes?
- **Redes:** autor↔pacote (bipartida) + pacote↔pacote.
- **Dados/construção:** identificar **influenciadores** pelos critérios de **Farias et al. 2019** (centralidades na rede de contribuidores); mapear os pacotes que cada um mantém.
- **Teste:** **remoção do influenciador** (e órfãos resultantes) → fragmentação (Δ componente gigante, Δ alcançabilidade, cascata via *reverse-dependencies*). Cruzar com desafios de manutenção de **Anzt et al. 2020**.
- **Lit.:** Farias et al. 2019 (influenciadores), Korkmaz et al. 2018 (contributor networks), Anzt et al. 2020 (sustentabilidade), Jansen 2014 + Iansiti–Levien 2004 (saúde/keystone).

---

## Resultado transversal: Diagnóstico de sustentabilidade + Análise evolutiva (Leis de Lehman)
- **Dados:** snapshots temporais do **CRAN archive** → crescimento (super-linear), complexidade (razão deps transitivas/diretas), qualidade (políticas/arquivamentos).
- **Saúde (Iansiti–Levien):** Produtividade / Robustez / Criação de nicho; + downloads (`cranlogs`), reverse-deps, frequência de update, nº de mantenedores.
- **Lit.:** Mora-Cantallops 2020 (evolution & prospects, ARIMA/Lehman), German 2013.

---

## Onde o ERA entra (FUTS — otimização com objetivo escalar)
**Princípio:** o ERA serve para QUALQUER tarefa com um **score escalar** a maximizar via geração de código — não só predição. NÃO se aplica a *medir* métricas descritivas (centralidade, modularidade, NODF, H2′…); isso roda direto no `topology.R` com algoritmos estabelecidos. Usos previstos, por aderência:

1. **Otimizar o extrator artigo→pacote** — objetivo = **F1 vs. gold set (SoMeSci/CZI)**. Fecha o gargalo de recall do detector do Rinco. *(método, não predição)*
2. **Modelo gerador/nulo da rede** — objetivo = **goodness-of-fit** entre métricas simuladas e observadas (connectance/modularidade/grau). Puxa a expertise de IBM do autor (de Alvarenga et al. 2022).
3. **Seleção de modelo estatístico (ERGM)** da rede — objetivo = ajuste (log-verossimilhança/AIC).
4. **Otimização de algoritmo/desempenho** — ex.: detecção de comunidades que maximize Q dentro do limite de tempo no grafo grande do CRAN (score = Q − penalidade de runtime).
5. **Predição de saúde/abandono de pacote** — features de rede → **AUC/F1** sobre arquivamentos do CRAN archive. = marco "Relatório de Diagnóstico de Sustentabilidade".

**Ressalva metodológica:** o núcleo analítico publicável usa métodos estabelecidos (Beckett/Louvain/etc.). Reservar o ERA para tarefas com **gold standard** (extrator) ou onde a **inovação metodológica é a contribuição** (modelo gerador), sempre com **validação e curadoria humana** (ver `docs/metodologia-pesquisa.md` no Rinco).
**Ajuste técnico:** adaptar `implementation/llm.py` (Gemini → **Claude**) + implementar o `Sandbox` (hoje é stub).

---

## Recomendações críticas (para fortalecer a proposta)
1. **Metáfora "keystone" tem dois sentidos** — esclarecer: (a) *espécie-chave ecológica* (remoção causa colapso desproporcional → exatamente H1/H3 por remoção de nós) vs (b) *keystone SECO* (Iansiti–Levien: líder de plataforma/organização). O RSE-como-espécie-chave é o sentido **(a)**; vale fixar o termo para não confundir com o keystone de negócios.
2. **Camada artigo↔pacote é o gargalo de dados (e o diferencial inédito).** A proposta lista "Artigos-Pacotes" nos resultados, mas H1–H3 se apoiam em deps + autor↔pacote. Falta a **estratégia de extração de menções de software** nos artigos de ecologia/clima → usar **CZI Software Mentions / SoMeSci / softcite**, ou mineração das seções Methods/Software. Definir isso cedo (marco Jul-Ago/26 "Base de dados").
3. **"Influenciador" (Farias) vive na rede social/de contribuidores**, não na de dependências — exige dados de **mantenedores/contribuidores** (CRAN `Authors@R`, GitHub `cran/*` mirror, METACRAN). Garantir essa fonte para H3.
4. **Recorte ecologia/clima precisa de critério reprodutível** — fixar (CRAN Task Views + seed-list + expansão por vizinhança) e documentar, pois define toda a sub-rede.

---

## Referências do rascunho × corpus (a ler em seguida)
- [1] Felderer et al. 2025 (RSE Research) → `PosDoc-UniRio\3685265.pdf` — **ler**.
- [5] Anzt et al. 2020 (sustainable research software, F1000) → `PosDoc-UniRio\RSE\f5029307-…23224_-_axel_loewe_v2.pdf` — **ler**.
- Farias et al. 2019 (influenciadores) → `…\Artigos\What_Characterizes_an_Influencer_in_Software_Ecosystems.pdf` / `prePrintIEEE_Influencer.pdf` — **ler**.

## Extrações operacionais (Felderer, Anzt, Farias — lidos 2026-06-23)

### Felderer et al. 2025 (RSE Research) — fundamenta a postura
- "RSE research aims to improve the scholarly understanding of research software development, and to develop methods, techniques and tools to improve RSE practice." → autoriza tratar o **ecossistema R como objeto de pesquisa empírica** (não só ferramenta).
- Recomendam explicitamente **empirical SE / mining de repositórios** como método (Ralph et al., Empirical Standards) → cobertura metodológica para minerar CRAN/GitHub.
- Taxonomia com **migração de categorias** (Modeling/Analytics → Infrastructure) → análogo a **sucessão/nicho ecológico** (pacote de pesquisa que vira infraestrutura core). FAIR4RS como base de sustentabilidade.

### Anzt et al. 2020 (sustentabilidade) — munição para H3 e diagnóstico
- **Métrica de abandono (citável):** via Hasselbring et al. 2019 — "one third of research software repositories have a lifespan ... of less than one day (median: 15 days)"; muitos códigos publicados só para acompanhar o paper e "not maintained thereafter".
- **Raiz sociotécnica:** "lack of long-term funding for research software engineers (RSEs)" é "one main factor for the poor sustainability"; desenvolvedores "at a disadvantage (e.g., they publish fewer papers)". → sustenta RSE-como-espécie-chave e o desalinhamento de incentivos.
- **Falha em cascata:** reprodutibilidade quebra quando o ambiente/dependências evoluem sem manutenção. **CRAN citado como hub** disciplinar de importância global.
- Crise de reprodutibilidade: software ruim "clearly is a contributing factor". Demanda reprimida: 1ª chamada DFG "oversubscribed by a factor of 10–15".
- Refs valiosas p/ R: **Li, Yan & Feng 2017** ("How Is R Cited in Research Outputs?"), **Li, Chen & Yan 2019** (impacto via citações do pacote **lme4**), rOpenSci software peer review.

### Farias, Wiese & Santos 2019 (influenciadores) — ⚠️ é SURVEY, não rede
- **Os 2 arquivos são o mesmo trabalho** (IEEE Software 36(1):42–47, 2019; um é o preprint). Citação canônica confirmada.
- **NÃO traz métricas de rede prontas.** É survey de percepção (npm, 663 projetos; 242 respostas) sobre **8 características** de influenciador (Likert): closeness to owner, long-time interaction, status in project, popularity, content value, source of learning, code contribution, comments.
- **Vencedoras:** *long-time interaction*, *participation with code contribution*, *status in project*. **Rejeitadas:** *popularity on GitHub*, *closeness to owner* (influência é **local ao projeto**).
- Papéis (Crowston et al. 2004): **integrators** (core, merge) vs **collaborators** (≥1 PR merged).
- **Operacionalização p/ H3 (traduzir características → proxies no CRAN, documentar a tradução):**
  - long-time interaction → longevidade como maintainer (tempo desde 1ª submissão; nº de releases mantidos).
  - code contribution → nº de pacotes onde é `Maintainer`/`aut`/`cre` (Authors@R).
  - content value → impacto a jusante (reverse-deps; downloads `cranlogs`).
  - status in project → ser `cre` (não só `aut`).
  - popularity / closeness → **peso menor** (foram rejeitadas) — usar só como controle.
  - **Definir influenciador** = top 5–10% por grau-de-autor ponderado por reverse-deps (corte transparente, pois o paper não dá threshold). Betweenness/in-degree = extensão NOSSA, declarar como tal.
  - **Simulação H3:** remover nó-autor (e órfãos onde é único maintainer) → recalcular componente gigante, nº de componentes, modularidade, pacotes sem maintainer; comparar **ataque dirigido vs. remoção aleatória** (Barabási) com teste estatístico.

> **Nota:** o paper Farias, Wiese & Santos 2019 (citado em H3) é survey de percepção, **sem** métodos de rede. Os métodos de rede a reutilizar vêm do **artigo do próprio autor** (de Alvarenga et al. 2022, JEB) — ver abaixo.

---

## Métodos reutilizáveis do artigo do AUTOR — de Alvarenga et al. 2022 (JEB) ⭐
**de Alvarenga, Borges, Jorge, Varassin & Araújo (2022), J. Evol. Biol. 35(1):134–145 (DOI 10.1111/jeb.13956).** O autor (Allan) escreveu o código R. É um IBM de redes antagonistas consumidor–recurso, analisado com `bipartite` em R. **A "lente ecológica" do pós-doc é transferência direta deste método** — não metáfora. Código/dados: Zenodo 10.5281/zenodo.4606671.

| Método no paper (ecologia) | Transferência p/ o pós-doc (R como ecossistema) | Hipótese |
|---|---|---|
| Matriz de interação Nx×Ny (recurso×consumidor); célula = nº de gerações com interação | Matriz bipartida **autor×pacote** ou **artigo×pacote**; célula = peso (co-ocorrência / persistência) | H2/H3 |
| **Interaction persistence network** (persistência temporal, janelas de gerações) | **Persistência das interações** autor↔pacote / artigo↔pacote ao longo de releases/anos | **H2 (é exatamente o método pedido)** |
| **Connectance C** (não-zero/tamanho), via `bipartite` (Dormann et al. 2020) | conectância da sub-rede eco/clima | H1 |
| **Modularidade via DIRTLPAwb+** (`computeModules`, Beckett 2016) | comunidades de pacotes/autores = "unidades" sociotécnicas | H1/H2 |
| **Especialização H2′** (`H2fun`, Blüthgen et al. 2006) | autores generalistas vs especialistas; pacotes nicho vs genéricos | H2 |
| Modularidade → **resiliência/contenção de perturbação** (Stouffer & Bascompte 2011; Thébault & Fontaine) | módulos **contêm falhas em cascata** → base teórica de robustez/fragmentação | **H1/H3** |
| Normalização por **null model** | comparação observado vs aleatório (vs Erdős–Rényi) | H1 |
| "Coevolutionary units = módulos persistentes" | **"unidades sociotécnicas" = módulos autor–pacote persistentes** (conceito-ponte) | H2 |

**Implicações fortes para a proposta:**
- A **H2** ("persistência das interações") é, na prática, **o método de rede que o autor já desenvolveu** em ecologia, agora transferido para SECO → continuidade metodológica e qualificação única do candidato.
- Usar as **mesmas funções** (`computeModules`/DIRTLPAwb+, `H2fun`, connectance do `bipartite`) que ele já domina → reprodutibilidade e baixo custo de implementação.
- O resultado ecológico "modularidade contém perturbação entre módulos" é o **argumento teórico** para H1 (robustez) e H3 (saída de hub/influenciador fragmenta — mas a fragmentação tende a ficar contida no módulo).
- Avaliar reuso direto do **código R do Zenodo** como template de pipeline `bipartite`.

## Próximos passos sugeridos
1. ✅ Lidos Felderer, Anzt, Farias (extrações acima).
2. ✅ Fonte dos métodos de rede identificada: **de Alvarenga et al. 2022 (JEB)** — mapeamento acima.
3. (Opcional) Inspecionar o **código R do Zenodo** (10.5281/zenodo.4606671) para reaproveitar o pipeline `bipartite`.
4. Localizar no OpenAlex (mailto allan.baptista@gmail.com) + triar candidatos do snowball por hipótese.
5. Definir o critério do recorte ecologia/clima e a estratégia artigo↔pacote (CZI/SoMeSci).
6. Prototipar a coleta CRAN em R (`CRAN_package_db`) — teste rápido já que o R está instalado.
