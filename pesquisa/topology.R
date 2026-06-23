# topology.R — Módulo de Ciência de Redes para o pós-doc (H1/H2/H3)
# Padrão Rinco: funções *_process PURAS + topology_main() faz I/O via JSON (stdin/stdout).
# Deps: igraph, bipartite, jsonlite. Opcional: poweRlaw (ajuste power-law rigoroso, Clauset et al.).
# Destino futuro: scripts/r/R/topology.R no repo Rinco (+ wrapper scripts/r/topology.R + endpoint Plumber).

suppressPackageStartupMessages({
  library(igraph)
  library(bipartite)
  library(jsonlite)
})

`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# =============================== HELPERS ===============================

# Reconstrói um igraph (unimodal) a partir de nodes/edges no formato do Rinco.
.build_igraph <- function(graph, directed = FALSE) {
  nodes <- graph$nodes; edges <- graph$edges
  v <- data.frame(name = as.character(nodes$id), stringsAsFactors = FALSE)
  if (!is.null(nodes$label)) v$label <- as.character(nodes$label)
  if (!is.null(nodes$type))  v$type  <- as.character(nodes$type)
  if (is.null(edges) || NROW(edges) == 0) {
    return(graph_from_data_frame(
      data.frame(from = character(0), to = character(0)),
      directed = directed, vertices = v))
  }
  e <- data.frame(from = as.character(edges$source),
                  to   = as.character(edges$target), stringsAsFactors = FALSE)
  if (!is.null(edges$weight)) e$weight <- as.numeric(edges$weight)
  graph_from_data_frame(e, directed = directed, vertices = v)
}

# Reconstrói matriz de incidência bipartida (linhas = typeA, colunas = typeB).
.build_incidence <- function(graph, typeA, typeB) {
  nodes <- graph$nodes; edges <- graph$edges
  A <- as.character(nodes$id[nodes$type == typeA])
  B <- as.character(nodes$id[nodes$type == typeB])
  mat <- matrix(0, length(A), length(B), dimnames = list(A, B))
  if (!is.null(edges) && NROW(edges) > 0) {
    for (i in seq_len(NROW(edges))) {
      s <- as.character(edges$source[i]); t <- as.character(edges$target[i])
      w <- if (!is.null(edges$weight)) as.numeric(edges$weight[i]) else 1
      if (s %in% A && t %in% B)      mat[s, t] <- mat[s, t] + w
      else if (t %in% A && s %in% B) mat[t, s] <- mat[t, s] + w
    }
  }
  mat
}

# Métricas bipartidas (mesmo conjunto do JEB 2022 + as já usadas no Rinco), com guardas de custo.
.bipartite_metrics <- function(mat) {
  out <- list(connectance = sum(mat > 0) / (nrow(mat) * ncol(mat)),
              nrow = nrow(mat), ncol = ncol(mat), links = sum(mat > 0))
  if (nrow(mat) >= 2 && ncol(mat) >= 2 && sum(mat > 0) >= 4) {
    nl <- tryCatch(bipartite::networklevel(mat, index = c("weighted NODF", "H2")),
                   error = function(e) c(`weighted NODF` = NA, H2 = NA))
    out$weighted_NODF <- unname(nl["weighted NODF"])
    out$H2 <- unname(nl["H2"])
    if (nrow(mat) * ncol(mat) <= 2500) {  # computeModules é caro
      mods <- tryCatch(bipartite::computeModules(mat, method = "Beckett"),
                       error = function(e) NULL)
      out$modularity <- if (!is.null(mods)) mods@likelihood else NA
    } else out$modularity <- NA
  }
  out
}

# Curva de robustez: remove nós em ordem e mede a fração no maior componente (LCC).
# R = área sob a curva LCC × fração removida (Schneider et al. 2011); 0.5≈robusto, ~0≈frágil.
.attack_curve <- function(g, order = c("degree", "betweenness", "random"), seed = 42) {
  order <- match.arg(order)
  n <- vcount(g)
  if (n == 0) return(list(order = order, R = NA, frac_removed = numeric(0), giant = numeric(0)))
  ord <- switch(order,
    degree      = order(degree(g),      decreasing = TRUE),
    betweenness = order(betweenness(g), decreasing = TRUE),
    random      = { set.seed(seed); sample(seq_len(n)) })
  names_ord <- V(g)$name[ord]
  gg <- g; giant <- numeric(n + 1)
  giant[1] <- max(components(gg)$csize) / n
  for (k in seq_len(n)) {
    gg <- delete_vertices(gg, names_ord[k])
    giant[k + 1] <- if (vcount(gg) > 0) max(components(gg)$csize) / n else 0
  }
  list(order = order, R = sum(giant) / (n + 1),
       frac_removed = (0:n) / n, giant = giant)
}

# =============================== H1: ROBUSTEZ TOPOLÓGICA ===============================
topology_robustness_process <- function(graph, opts = list()) {
  directed <- isTRUE(opts$directed)             # package-dependency = dirigido
  g  <- .build_igraph(graph, directed = directed)
  gu <- as.undirected(g, mode = "collapse")
  n <- vcount(gu); m <- ecount(gu)
  if (n < 3) return(list(error = "rede pequena demais (n<3)", n = n))

  # Small-world (Humphries & Gurney): sigma = (C/C_rand)/(L/L_rand) > 1
  C <- transitivity(gu, type = "global")
  L <- mean_distance(gu, unconnected = TRUE)
  set.seed(42); reps <- 20; cr <- lr <- numeric(reps)
  for (i in seq_len(reps)) {
    rg <- sample_gnm(n, m, directed = FALSE)
    cr[i] <- transitivity(rg, type = "global")
    lr[i] <- mean_distance(rg, unconnected = TRUE)
  }
  C_rand <- mean(cr, na.rm = TRUE); L_rand <- mean(lr, na.rm = TRUE)
  sigma <- (C / C_rand) / (L / L_rand)

  # Scale-free: ajuste power-law no grau (poweRlaw rigoroso; senão igraph::fit_power_law)
  deg <- degree(gu); deg <- deg[deg > 0]
  pl <- tryCatch({
    if (requireNamespace("poweRlaw", quietly = TRUE)) {
      mpl <- poweRlaw::displ$new(deg); mpl$setXmin(poweRlaw::estimate_xmin(mpl))
      list(method = "poweRlaw", alpha = mpl$getPars(), xmin = mpl$getXmin())
    } else {
      fp <- fit_power_law(deg)
      list(method = "igraph", alpha = fp$alpha, xmin = fp$xmin, ks_p = fp$KS.p)
    }
  }, error = function(e) NULL)

  comp <- components(gu)
  list(
    n = n, m = m, density = edge_density(gu),
    assortativity = assortativity_degree(gu),
    clustering_global = C, avg_path_length = L,
    small_world_sigma = sigma, small_world = isTRUE(sigma > 1),
    power_law = pl,
    components = list(count = comp$no, giant_frac = max(comp$csize) / n),
    articulation_points = length(articulation_points(gu)),
    attack_targeted = .attack_curve(gu, "degree"),   # H1: alvo em hubs
    attack_random   = .attack_curve(gu, "random")    # controle
  )
}

# =============================== H3: CENTRALIDADES + REMOÇÃO DE INFLUENCIADOR ===============================
topology_centrality_process <- function(graph, opts = list()) {
  g  <- .build_igraph(graph, directed = isTRUE(opts$directed))
  gu <- as.undirected(g, mode = "collapse")
  w  <- if (!is.null(E(gu)$weight)) E(gu)$weight else NULL
  wdist <- if (!is.null(w)) 1 / w else NULL  # betweenness/closeness tratam peso como distância

  cent <- data.frame(
    id          = V(gu)$name,
    type        = if (!is.null(V(gu)$type)) V(gu)$type else NA_character_,
    degree      = degree(gu),
    strength    = strength(gu, weights = w),
    betweenness = betweenness(gu, weights = wdist),
    closeness   = closeness(gu, weights = wdist),
    eigen       = eigen_centrality(gu, weights = w)$vector,
    pagerank    = page_rank(gu, weights = w)$vector,
    stringsAsFactors = FALSE)

  # Influenciador (proxy operacional de Farias et al. 2019 — documentar tradução):
  # participação por código (degree) + valor/impacto (strength) + ponte (betweenness).
  q <- opts$influencer_quantile %||% 0.90
  z <- function(x) { s <- sd(x); if (is.na(s) || s == 0) x * 0 else (x - mean(x)) / s }
  cent$influencer_score <- z(cent$degree) + z(cent$strength) + z(cent$betweenness)
  cent$is_influencer <- cent$influencer_score >= quantile(cent$influencer_score, q, na.rm = TRUE)

  res <- list(centralities = cent, influencer_quantile = q)

  # Se bipartido (autor↔pacote): extinção secundária ao remover autores em ordem de influência.
  # bipartite::second.extinct: remove o nível 'lower' (linhas=autores) e mede extinções no 'higher' (pacotes).
  if (!is.null(opts$typeA) && !is.null(opts$typeB)) {
    mat <- .build_incidence(graph, opts$typeA, opts$typeB)  # linhas=autores, colunas=pacotes
    if (nrow(mat) >= 3 && ncol(mat) >= 3) {
      ext_order <- order(rowSums(mat > 0), decreasing = TRUE)  # influenciadores primeiro
      se_t <- tryCatch(bipartite::second.extinct(mat, participant = "lower",
                        method = "external", ext.row = ext_order), error = function(e) NULL)
      se_r <- tryCatch(bipartite::second.extinct(mat, participant = "lower",
                        method = "random", nrep = 50), error = function(e) NULL)
      res$secondary_extinction <- list(
        robustness_targeted = if (!is.null(se_t)) bipartite::robustness(se_t) else NA,
        robustness_random   = if (!is.null(se_r)) bipartite::robustness(se_r) else NA)
    }
  }
  res
}

# =============================== H2: PERSISTÊNCIA TEMPORAL + CONGRUÊNCIA ===============================
# snapshots = lista de grafos (mesmo formato) por janela de tempo.
# Replica o método "interaction persistence network" do de Alvarenga et al. 2022 (JEB).
topology_persistence_process <- function(snapshots, opts = list()) {
  typeA <- opts$typeA; typeB <- opts$typeB
  mats <- lapply(snapshots, function(s) .build_incidence(s, typeA, typeB))
  allA <- sort(unique(unlist(lapply(mats, rownames))))
  allB <- sort(unique(unlist(lapply(mats, colnames))))
  pres <- matrix(0, length(allA), length(allB), dimnames = list(allA, allB))
  for (mm in mats) pres[rownames(mm), colnames(mm)] <-
      pres[rownames(mm), colnames(mm)] + (mm > 0)
  # pres[i,j] = nº de janelas com interação => matriz de persistência (quantitativa)
  list(n_windows = length(snapshots),
       dim = dim(pres),
       persistence_metrics = .bipartite_metrics(pres))
}

# Congruência sociotécnica: módulos da rede técnica (deps) vs social (coautoria) via NMI/ARI.
topology_congruence_process <- function(tech_graph, social_graph, opts = list()) {
  gt <- as.undirected(.build_igraph(tech_graph),   mode = "collapse")
  gs <- as.undirected(.build_igraph(social_graph), mode = "collapse")
  common <- intersect(V(gt)$name, V(gs)$name)
  if (length(common) < 3) return(list(error = "poucos nós em comum", n_common = length(common)))
  ct <- cluster_louvain(gt); cs <- cluster_louvain(gs)
  mt <- membership(ct)[common]; ms <- membership(cs)[common]
  list(n_common = length(common),
       modularity_tech = modularity(ct), modularity_social = modularity(cs),
       nmi = compare(mt, ms, method = "nmi"),
       adjusted_rand = compare(mt, ms, method = "adjusted.rand"))
}

# =============================== I/O (padrão Rinco) ===============================
topology_main <- function() {
  setTimeLimit(cpu = 60, elapsed = 90, transient = TRUE)
  input <- jsonlite::fromJSON(file("stdin"), simplifyVector = TRUE)
  op <- input$op %||% "centrality"
  res <- tryCatch(switch(op,
    robustness  = topology_robustness_process(input$graph, input$opts),
    centrality  = topology_centrality_process(input$graph, input$opts),
    persistence = topology_persistence_process(input$snapshots, input$opts),
    congruence  = topology_congruence_process(input$tech, input$social, input$opts),
    stop(paste("op desconhecida:", op))
  ), error = function(e) list(error = conditionMessage(e), op = op))
  cat(jsonlite::toJSON(res, auto_unbox = TRUE, na = "null", digits = 6))
}

if (sys.nframe() == 0L) topology_main()
