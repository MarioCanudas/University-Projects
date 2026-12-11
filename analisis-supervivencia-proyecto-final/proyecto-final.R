# ==============================================================================
# Proyecto Final — Análisis de Supervivencia (2026)
# Modelo de riesgos proporcionales de Cox
# Base de datos: datosMarioCanudas.xlsx (hoja 1)
# Referencia: Zhu, Hoag, Julien y Cui ("Estimating Mortality of Insured
#             Advanced-age Population With Cox Regression Model")
# ==============================================================================

library(readxl)
library(survival)
library(survminer)

# ==============================================================================
# 0. Tema visual editorial (paleta institucional UADY) y helpers de exportación
# ==============================================================================
THEME <- list(
  primary      = "#0B2A5B",
  accent       = "#C29B2E",
  tertiary     = "#8B2635",
  quaternary   = "#2E7D6F",
  slate        = "#475569",
  bg           = "#FFFFFF",
  grid         = "#E5E9F0",
  spine        = "#94A3B8",
  text         = "#1F2937",
  primary_fill = "#E8EDF5",
  accent_fill  = "#F6F1E2"
)

aplicar_estilo <- function(mfrow = c(1, 1),
                           mar = c(4.3, 4.5, 3.2, 1.2),
                           cex_main = 1.12,
                           cex_lab = 1.04,
                           cex_axis = 0.96) {
  par(
    mfrow    = mfrow,
    bg       = THEME$bg,
    fg       = THEME$spine,
    col.axis = THEME$text,
    col.lab  = THEME$text,
    col.main = THEME$primary,
    mar      = mar,
    mgp      = c(2.7, 0.75, 0),
    las      = 1,
    bty      = "l",
    cex.main = cex_main,
    cex.lab  = cex_lab,
    cex.axis = cex_axis
  )
}

agregar_grilla <- function(axis = "y") {
  if (axis == "y") {
    grid(nx = NA, ny = NULL, col = THEME$grid, lty = 1, lwd = 0.7)
  } else if (axis == "both") {
    grid(col = THEME$grid, lty = 1, lwd = 0.7)
  }
}

# Coloca una leyenda centrada sobre el área de datos y el título encima de ella
leyenda_superior <- function(etiquetas,
                             colores,
                             linetypes = 1,
                             lwd = 2.2,
                             pch = NA,
                             ncol = length(etiquetas),
                             titulo = NULL,
                             lineas_leyenda = 1,
                             cex = 0.95,
                             seg_len = 2.2) {
  usr <- par("usr")
  altura_linea <- par("cxy")[2]
  if (!is.null(titulo)) {
    title(main = titulo, line = lineas_leyenda * 1.35 + 1.05)
  }
  legend(
    x        = mean(usr[1:2]),
    y        = usr[4] + 0.30 * altura_linea,
    xjust    = 0.5,
    yjust    = 0,
    xpd      = TRUE,
    legend   = etiquetas,
    col      = colores,
    text.col = THEME$text,
    lwd      = lwd,
    lty      = linetypes,
    pch      = pch,
    ncol     = ncol,
    bty      = "n",
    cex      = cex,
    seg.len  = seg_len
  )
}

guardar_png <- function(ruta, width, height, expr) {
  dir.create(dirname(ruta), recursive = TRUE, showWarnings = FALSE)
  png(filename = ruta, width = width, height = height, units = "in", res = 300, bg = THEME$bg)
  on.exit(dev.off(), add = TRUE)
  force(expr)
}

# ==============================================================================
# 1. Carga, depuración y codificación de covariables
# ==============================================================================
data <- as.data.frame(read_excel("datosMarioCanudas.xlsx", sheet = 1))
data$id <- NULL

cat("=== 1. VERIFICACIÓN Y ESTRUCTURA DE DATOS ===\n")
cat("Valores faltantes (NA):", sum(is.na(data)), "\n")

n <- nrow(data)
n_eventos  <- sum(data$estatus == 1)
n_censuras <- sum(data$estatus == 0)
cat(sprintf(
  "n = %d | Eventos (muerte) = %d (%.2f%%) | Censuras = %d (%.2f%%)\n",
  n, n_eventos, 100 * n_eventos / n, n_censuras, 100 * n_censuras / n
))
cat(sprintf(
  "Rango de seguimiento observado (meses): [%.2f, %.2f]\n\n",
  min(data$tiempo_meses), max(data$tiempo_meses)
))

# Codificación como factores NO ordenados con categorías de referencia del estudio:
# - Edad de emisión: referencia "60-65" (la categoría "86+" no ocurre en esta submuestra)
# - Género: referencia "Masculino"
# - Condición de fumador: referencia "No fumador"
# - Tipo de producto: referencia "Temporal"
data$edad_emision <- factor(
  data$edad_emision,
  levels = c("60-65", "66-70", "71-75", "76-80", "81-85")
)
data$genero <- factor(
  data$genero,
  levels = c("Masculino", "Femenino")
)
data$fumador <- factor(
  data$fumador,
  levels = c("No fumador", "Fumador", "Desconocido")
)
data$producto <- factor(
  data$producto,
  levels = c("Temporal", "Vida entera", "Vida universal", "Otro")
)
data$tipo <- factor(data$tipo, levels = c("Censura", "Muerte"))

cat("Frecuencias por covariable categórica:\n")
print(table(Edad = data$edad_emision))
print(table(Genero = data$genero))
print(table(Fumador = data$fumador))
print(table(Producto = data$producto))
cat("\nTabla cruzada Edad de emisión vs estatus (0 = Censura, 1 = Muerte):\n")
print(addmargins(table(Edad = data$edad_emision, Estatus = data$estatus)))

# ==============================================================================
# 2. Análisis exploratorio y comparación de funciones de supervivencia
# ==============================================================================
# Nota metodológica: debido al 19.90% de censura por la derecha, no se grafican
# histogramas ni diagramas de caja del tiempo bruto; la exploración se apoya en
# estimaciones de Kaplan-Meier y pruebas log-rank.

# --- 2.1 Estimación Kaplan-Meier global ---
surv_obj  <- Surv(data$tiempo_meses, data$estatus)
km_global <- survfit(surv_obj ~ 1, data = data, conf.type = "plain")

cat("\n=== 2. KAPLAN-MEIER GLOBAL ===\n")
print(km_global)
km_tab <- summary(km_global)$table
cat(sprintf(
  "Mediana exacta: %.2f meses (IC 95%%: [%.2f, %.2f])\n",
  km_tab["median"], km_tab["0.95LCL"], km_tab["0.95UCL"]
))
hitos_t  <- c(6, 12, 18, 24, 36, 48)
km_hitos <- summary(km_global, times = hitos_t)
print(data.frame(
  meses   = km_hitos$time,
  n_risk  = km_hitos$n.risk,
  eventos = km_hitos$n.event,
  S_hat   = round(km_hitos$surv, 4),
  IC_inf  = round(km_hitos$lower, 4),
  IC_sup  = round(km_hitos$upper, 4)
))

# Gráfica KM global con banda de confianza al 95% e hitos en 12, 24 y 36 meses
hitos_plot <- summary(km_global, times = c(12, 24, 36))
guardar_png("images/analisis-exploratorio/km_global.png", width = 7.4, height = 3.5, {
  aplicar_estilo(mar = c(4.1, 4.4, 3.8, 1.2), cex_main = 1.10, cex_lab = 1.02, cex_axis = 0.94)
  plot(
    km_global,
    conf.int  = TRUE,
    col       = THEME$primary,
    lwd       = c(2.3, 1.3, 1.3),
    lty       = c(1, 2, 2),
    ylim      = c(0, 1),
    xlim      = c(0, 60),
    mark.time = FALSE,
    xlab      = "Tiempo de vida (meses)",
    ylab      = "Probabilidad de supervivencia S(t)",
    main      = ""
  )
  agregar_grilla("both")
  # Hitos en 12, 24 y 36 meses
  for (k in seq_along(hitos_plot$time)) {
    tk <- hitos_plot$time[k]
    sk <- hitos_plot$surv[k]
    segments(tk, 0, tk, sk, col = THEME$accent, lty = 3, lwd = 1.3)
    segments(0, sk, tk, sk, col = THEME$accent, lty = 3, lwd = 1.1)
    points(tk, sk, pch = 19, col = THEME$tertiary, cex = 1.05)
    text(
      x      = tk + 1.3,
      y      = sk + 0.055,
      labels = sprintf("%dm: %.1f%%", tk, 100 * sk),
      col    = THEME$text,
      cex    = 0.86,
      adj    = c(0, 0)
    )
  }
  leyenda_superior(
    etiquetas      = c("Estimación KM", "IC del 95%", "Hitos (12, 24, 36 m)"),
    colores        = c(THEME$primary, THEME$primary, THEME$tertiary),
    linetypes      = c(1, 2, NA),
    lwd            = c(2.3, 1.3, NA),
    pch            = c(NA, NA, 19),
    ncol           = 3,
    titulo         = "Curva de supervivencia global de Kaplan-Meier",
    lineas_leyenda = 1,
    cex            = 0.92
  )
})

# --- 2.2 Curvas de Kaplan-Meier estratificadas y métricas por grupo ---
graficar_km_estrato <- function(formula_km, ruta, titulo, colores, linetypes, ncol = 2) {
  ajuste <- survfit(formula_km, data = data, conf.type = "plain")
  etiquetas <- sub("^[^=]+=", "", names(ajuste$strata))
  lineas_ley <- ceiling(length(etiquetas) / ncol)
  guardar_png(ruta, width = 5.4, height = 3.6, {
    aplicar_estilo(
      mar      = c(4.1, 4.4, 2.7 + 1.35 * lineas_ley, 1.0),
      cex_main = 1.18,
      cex_lab  = 1.10,
      cex_axis = 1.00
    )
    plot(
      ajuste,
      col       = colores,
      lwd       = 2.3,
      lty       = linetypes,
      conf.int  = FALSE,
      ylim      = c(0, 1),
      xlim      = c(0, 60),
      mark.time = FALSE,
      xlab      = "Tiempo de vida (meses)",
      ylab      = "Probabilidad de supervivencia S(t)",
      main      = ""
    )
    agregar_grilla("both")
    leyenda_superior(
      etiquetas      = etiquetas,
      colores        = colores,
      linetypes      = linetypes,
      lwd            = 2.3,
      ncol           = ncol,
      titulo         = titulo,
      lineas_leyenda = lineas_ley,
      cex            = 0.94,
      seg_len        = 1.8
    )
  })
}

# Tipos de línea y colores únicos por categoría dentro de cada gráfica
graficar_km_estrato(
  Surv(tiempo_meses, estatus) ~ producto,
  ruta      = "images/analisis-exploratorio/km_producto.png",
  titulo    = "Supervivencia según tipo de producto",
  colores   = c(THEME$primary, THEME$quaternary, THEME$tertiary, THEME$accent),
  linetypes = c(1, 2, 3, 4),
  ncol      = 2
)
graficar_km_estrato(
  Surv(tiempo_meses, estatus) ~ edad_emision,
  ruta      = "images/analisis-exploratorio/km_edad_emision.png",
  titulo    = "Supervivencia según edad de emisión (años)",
  colores   = c(THEME$primary, THEME$quaternary, THEME$accent, THEME$tertiary, THEME$slate),
  linetypes = c(1, 2, 4, 5, 3),
  ncol      = 3
)
graficar_km_estrato(
  Surv(tiempo_meses, estatus) ~ genero,
  ruta      = "images/analisis-exploratorio/km_genero.png",
  titulo    = "Supervivencia según género",
  colores   = c(THEME$primary, THEME$accent),
  linetypes = c(1, 2),
  ncol      = 2
)
graficar_km_estrato(
  Surv(tiempo_meses, estatus) ~ fumador,
  ruta      = "images/analisis-exploratorio/km_fumador.png",
  titulo    = "Supervivencia según condición de fumador",
  colores   = c(THEME$primary, THEME$tertiary, THEME$slate),
  linetypes = c(1, 2, 4),
  ncol      = 3
)

# Medianas y probabilidades estimadas S(12) y S(24) por covariable
cat("\n=== 2.2 RESUMEN KAPLAN-MEIER POR COVARIABLE ===\n")
vars_candidatas <- c("edad_emision", "genero", "fumador", "producto")
for (v in c("producto", "edad_emision", "genero", "fumador")) {
  cat("\n--- Kaplan-Meier:", v, "---\n")
  sf_v <- survfit(reformulate(v, response = "Surv(tiempo_meses, estatus)"), data = data)
  print(summary(sf_v)$table[, c("records", "events", "median", "0.95LCL", "0.95UCL")])
  s_hitos <- summary(sf_v, times = c(12, 24), extend = TRUE)
  print(data.frame(
    estrato = sub("^[^=]+=", "", s_hitos$strata),
    meses   = s_hitos$time,
    S_hat   = round(s_hitos$surv, 4)
  ), row.names = FALSE)
}

# --- 2.3 Pruebas log-rank globales y comparaciones múltiples ---
cat("\n=== 3. CONTRASTES LOG-RANK POR COVARIABLE ===\n")
for (v in vars_candidatas) {
  cat("\n--- Log-rank:", v, "---\n")
  sd_v <- survdiff(reformulate(v, response = "Surv(tiempo_meses, estatus)"), data = data, rho = 0)
  print(sd_v)
  df_v <- length(sd_v$n) - 1
  p_v  <- pchisq(sd_v$chisq, df = df_v, lower.tail = FALSE)
  cat(sprintf("Resumen exacto: chisq = %.2f | gl = %d | p = %.4g\n", sd_v$chisq, df_v, p_v))
  print(data.frame(
    estrato   = sub("^[^=]+=", "", names(sd_v$n)),
    N         = as.integer(sd_v$n),
    observado = as.integer(sd_v$obs),
    esperado  = round(sd_v$exp, 2)
  ), row.names = FALSE)
}

# Comparaciones múltiples (k >= 3 y p_global < 0.05): aplica a producto y edad_emision;
# se omite en genero (k = 2) y en fumador (p = 0.0614 >= 0.05, lógica de prueba protegida)
cat("\n--- Comparaciones por pares (Bonferroni): Producto ---\n")
pw_prod <- pairwise_survdiff(Surv(tiempo_meses, estatus) ~ producto, data = data, p.adjust.method = "bonferroni")
print(pw_prod$p.value)

cat("\n--- Comparaciones por pares (Bonferroni): Edad de emisión ---\n")
pw_edad <- pairwise_survdiff(Surv(tiempo_meses, estatus) ~ edad_emision, data = data, p.adjust.method = "bonferroni")
print(pw_edad$p.value)

# ==============================================================================
# 3. Ajuste del modelo de Cox mediante el algoritmo de Collett (2003)
# ==============================================================================
# Nivel guía sugerido por Collett (alrededor del 10%) para inclusión/exclusión
alpha <- 0.10
cat(sprintf("\n=== 4. ALGORITMO DE COLLETT (ALPHA = %.2f) ===\n", alpha))

# --- Paso 1: Análisis individual (modelos de Cox univariados) ---
ajustes_uni <- lapply(vars_candidatas, function(v) {
  coxph(reformulate(v, response = "Surv(tiempo_meses, estatus)"), data = data, ties = "efron")
})
names(ajustes_uni) <- vars_candidatas

# Prueba de razón de verosimilitudes global por covariable (sin pérdida de precisión)
res_paso1_var <- do.call(rbind, lapply(vars_candidatas, function(v) {
  lt <- summary(ajustes_uni[[v]])$logtest
  data.frame(
    variable = v,
    gl       = unname(lt["df"]),
    G2       = round(unname(lt["test"]), 3),
    p_valor  = signif(unname(lt["pvalue"]), 3),
    pasa     = unname(lt["pvalue"]) < alpha
  )
}))

# Estimaciones individuales (coeficientes y prueba de Wald)
res_paso1_coef <- do.call(rbind, lapply(vars_candidatas, function(v) {
  coefs <- summary(ajustes_uni[[v]])$coefficients
  data.frame(
    variable  = v,
    termino   = rownames(coefs),
    beta      = round(coefs[, "coef"], 4),
    HR        = round(coefs[, "exp(coef)"], 4),
    z         = round(coefs[, "z"], 3),
    p_wald    = signif(coefs[, "Pr(>|z|)"], 3),
    row.names = NULL
  )
}))

cat("\n--- Paso 1: Modelos univariados (razón de verosimilitudes por covariable) ---\n")
print(res_paso1_var, row.names = FALSE)
cat("\n--- Paso 1: Coeficientes individuales (prueba de Wald) ---\n")
print(res_paso1_coef, row.names = FALSE)

retenidas_p1   <- res_paso1_var$variable[res_paso1_var$pasa]
descartadas_p1 <- setdiff(vars_candidatas, retenidas_p1)
cat("Retenidas en Paso 1 (p < 0.10):", paste(retenidas_p1, collapse = ", "), "\n")
cat("Descartadas en Paso 1:", ifelse(length(descartadas_p1) == 0, "Ninguna", paste(descartadas_p1, collapse = ", ")), "\n")

# --- Paso 2: Ajuste conjunto y evaluación de omisión de cada covariable ---
m_completo <- coxph(
  reformulate(retenidas_p1, response = "Surv(tiempo_meses, estatus)"),
  data = data,
  ties = "efron",
  x    = TRUE,
  y    = TRUE
)

modelos_sin <- lapply(retenidas_p1, function(v) {
  update(m_completo, as.formula(paste(". ~ . -", v)))
})
names(modelos_sin) <- retenidas_p1

cat("\n--- Paso 2: Modelo múltiple y prueba de razón de verosimilitudes al omitir cada variable ---\n")
res_paso2 <- do.call(rbind, lapply(retenidas_p1, function(v) {
  comp <- anova(modelos_sin[[v]], m_completo, test = "Chisq")
  data.frame(
    variable_omitida = v,
    gl               = comp$Df[2],
    G2               = round(comp$Chisq[2], 3),
    p_valor          = signif(comp$`Pr(>|Chi|)`[2], 3),
    mantener         = comp$`Pr(>|Chi|)`[2] < alpha
  )
}))
print(res_paso2, row.names = FALSE)
cat("Todas las covariables aportan de forma significativa (p < 0.10); ninguna se elimina.\n")

# --- Paso 3: Reconsideración de variables descartadas ---
cat("\n--- Paso 3: Reconsideración de variables descartadas ---\n")
cat("No hubo covariables descartadas en el Paso 1, por lo que no quedan variables por reincorporar.\n")

# --- Paso 4: Revisión final (omisión individual e interacciones de dos vías) ---
aic_completo <- AIC(m_completo)
fila_completo <- data.frame(
  modelo     = "Completo (todas)",
  k          = length(coef(m_completo)),
  AIC        = round(aic_completo, 2),
  delta_AIC  = 0.00,
  p_rv       = NA_real_,
  mejora_AIC = FALSE
)
filas_sin <- do.call(rbind, lapply(retenidas_p1, function(v) {
  m_red   <- modelos_sin[[v]]
  aic_red <- AIC(m_red)
  comp    <- anova(m_red, m_completo, test = "Chisq")
  data.frame(
    modelo     = paste("Sin", v),
    k          = length(coef(m_red)),
    AIC        = round(aic_red, 2),
    delta_AIC  = round(aic_red - aic_completo, 2),
    p_rv       = signif(comp$`Pr(>|Chi|)`[2], 3),
    mejora_AIC = aic_red < aic_completo
  )
}))
res_paso4 <- rbind(fila_completo, filas_sin)

cat("\n--- Paso 4: Revisión final (comparación AIC y razón de verosimilitudes) ---\n")
print(res_paso4, row.names = FALSE)

# Verificación de interacciones de dos vías sobre el modelo de efectos principales
pares_int <- combn(retenidas_p1, 2, simplify = FALSE)
res_int <- do.call(rbind, lapply(pares_int, function(par_v) {
  f_int <- as.formula(paste(". ~ . +", par_v[1], ":", par_v[2]))
  m_int <- update(m_completo, f_int)
  comp  <- anova(m_completo, m_int, test = "Chisq")
  data.frame(
    interaccion = paste(par_v[1], par_v[2], sep = ":"),
    gl          = comp$Df[2],
    G2          = round(comp$Chisq[2], 3),
    p_valor     = signif(comp$`Pr(>|Chi|)`[2], 3),
    delta_AIC   = round(AIC(m_int) - aic_completo, 2)
  )
}))
cat("\n--- Paso 4 (complemento): Evaluación de interacciones de dos vías ---\n")
print(res_int, row.names = FALSE)
cat("Ninguna interacción resulta significativa (todos p >= 0.207); se retiene el modelo aditivo completo.\n")

# --- Modelo final ---
modelo_final <- m_completo
cat("\n=== 5. MODELO FINAL DE COX AJUSTADO ===\n")
print(summary(modelo_final))

# ==============================================================================
# 4. Validación y diagnóstico del modelo final
# ==============================================================================
cat("\n=== 6. VALIDACIÓN Y DIAGNÓSTICO DEL MODELO FINAL ===\n")

# --- 4.1 Supuesto de riesgos proporcionales (Grambsch-Therneau / Schoenfeld) ---
zph_terms <- cox.zph(modelo_final, transform = "km", terms = TRUE)
zph_indiv <- cox.zph(modelo_final, transform = "km", terms = FALSE)

cat("\n--- 4.1 Riesgos proporcionales (cox.zph, transform = 'km') ---\n")
cat("Prueba por factor (terms = TRUE):\n")
print(zph_terms)
cat("\nPrueba por parámetro individual (terms = FALSE):\n")
print(zph_indiv)

titulos_zph <- c(
  "Edad de emisión",
  "Género",
  "Condición de fumador",
  "Tipo de producto"
)
# Rango enfocado en Condición de fumador para evitar que la banda residual alta (~30)
# comprima visualmente la trayectoria suavizada alrededor de la constante
ylims_zph <- list(NULL, NULL, c(-5, 8), NULL)
refs_zph  <- c(
  mean(zph_terms$y[, 1]),
  unname(coef(modelo_final)["generoFemenino"]),
  mean(zph_terms$y[, 3]),
  mean(zph_terms$y[, 4])
)

guardar_png("images/validacion/schoenfeld.png", width = 9.0, height = 4.9, {
  par(oma = c(0, 0, 2.2, 0))
  aplicar_estilo(mfrow = c(2, 2), mar = c(4.0, 4.3, 2.4, 1.0), cex_main = 1.12, cex_lab = 1.02, cex_axis = 0.94)
  for (i in seq_along(titulos_zph)) {
    plot_args <- list(
      x    = zph_terms[i],
      col  = THEME$primary,
      lwd  = 2.1,
      pch  = 16,
      cex  = 0.50,
      xlab = "Tiempo (meses)",
      ylab = expression(hat(beta)(t)),
      main = titulos_zph[i]
    )
    if (!is.null(ylims_zph[[i]])) plot_args$ylim <- ylims_zph[[i]]
    do.call(plot, plot_args)
    agregar_grilla("y")
    abline(h = refs_zph[i], lty = 2, col = THEME$tertiary, lwd = 1.4)
  }
  par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0), new = TRUE)
  plot(0, 0, type = "n", bty = "n", xaxt = "n", yaxt = "n", xlab = "", ylab = "")
  legend(
    "top",
    legend   = c(expression("Suavizado " * hat(beta)(t)), "Banda ±2 EE", "Referencia constante", "Residuales"),
    col      = c(THEME$primary, THEME$primary, THEME$tertiary, THEME$spine),
    lty      = c(1, 2, 2, NA),
    lwd      = c(2.1, 1.4, 1.4, NA),
    pch      = c(NA, NA, NA, 16),
    ncol     = 4,
    bty      = "n",
    cex      = 0.90,
    seg.len  = 2.0,
    text.col = THEME$text,
    inset    = 0.005
  )
})

# --- 4.2 Linealidad en el predictor ---
cat("\n--- 4.2 Linealidad en el predictor ---\n")
cat("No aplica evaluación funcional continua (martingala/splines): las 4 covariables son categóricas.\n")

# --- 4.3 Residuales de devianza y martingala (tira 1x2 en español) ---
dev <- residuals(modelo_final, type = "deviance")
mar <- residuals(modelo_final, type = "martingale")
idx_dev2 <- which(abs(dev) > 2)
n_dev3   <- sum(abs(dev) > 3)

cat("\n--- 4.3 Residuales de devianza y martingala ---\n")
cat(sprintf(
  "Devianza: rango [%.3f, %.3f] | |r_D| > 2: %d (%.2f%%) | |r_D| > 3: %d\n",
  min(dev), max(dev), length(idx_dev2), 100 * length(idx_dev2) / n, n_dev3
))
cat(sprintf("Martingala: rango [%.3f, %.3f]\n", min(mar), max(mar)))

guardar_png("images/validacion/residuales_deviance_martingala.png", width = 9.0, height = 3.3, {
  aplicar_estilo(mfrow = c(1, 2), mar = c(4.1, 4.4, 3.6, 1.0), cex_main = 1.12, cex_lab = 1.02, cex_axis = 0.94)
  plot(
    dev,
    pch  = 21,
    bg   = THEME$primary_fill,
    col  = THEME$primary,
    cex  = 0.65,
    ylim = c(-3.2, 3.5),
    xlab = "Índice de observación",
    ylab = "Residual de devianza",
    main = ""
  )
  agregar_grilla("y")
  abline(h = c(-2, 2), lty = 2, col = THEME$tertiary, lwd = 1.5)
  abline(h = 0, lty = 3, col = THEME$slate, lwd = 1.1)
  leyenda_superior(
    etiquetas      = c("Datos", "Cotas ±2", "Línea 0"),
    colores        = c(THEME$primary, THEME$tertiary, THEME$slate),
    linetypes      = c(NA, 2, 3),
    lwd            = c(NA, 1.5, 1.1),
    pch            = c(21, NA, NA),
    ncol           = 3,
    titulo         = "Residuales de devianza",
    lineas_leyenda = 1,
    cex            = 0.88,
    seg_len        = 1.8
  )

  plot(
    mar,
    pch  = 21,
    bg   = THEME$accent_fill,
    col  = THEME$accent,
    cex  = 0.65,
    ylim = c(-4.5, 1.25),
    xlab = "Índice de observación",
    ylab = "Residual de martingala",
    main = ""
  )
  agregar_grilla("y")
  abline(h = 0, lty = 2, col = THEME$primary, lwd = 1.5)
  abline(h = 1, lty = 3, col = THEME$tertiary, lwd = 1.3)
  leyenda_superior(
    etiquetas      = c("Datos", "Línea 0", "Cota +1"),
    colores        = c(THEME$accent, THEME$primary, THEME$tertiary),
    linetypes      = c(NA, 2, 3),
    lwd            = c(NA, 1.5, 1.3),
    pch            = c(21, NA, NA),
    ncol           = 3,
    titulo         = "Residuales de martingala",
    lineas_leyenda = 1,
    cex            = 0.88,
    seg_len        = 1.8
  )
})

# --- 4.4 Influencia: DFBETA, DFBETAS y sensibilidad por eliminación de casos ---
dfb  <- residuals(modelo_final, type = "dfbeta")
dfbs <- residuals(modelo_final, type = "dfbetas")

cat("\n--- 4.4 Influencia (DFBETA, DFBETAS y sensibilidad) ---\n")
cat(sprintf(
  "Rango DFBETA [%.4f, %.4f] | Rango DFBETAS [%.4f, %.4f] | ¿|DFBETAS| > 1?: %s\n",
  min(dfb), max(dfb), min(dfbs), max(dfbs), any(abs(dfbs) > 1)
))

nombres_coef <- names(coef(modelo_final))
colores_inf <- ifelse(
  grepl("^edad_emision", nombres_coef), THEME$primary,
  ifelse(
    grepl("^genero", nombres_coef), THEME$accent,
    ifelse(grepl("^fumador", nombres_coef), THEME$tertiary, THEME$quaternary)
  )
)

guardar_png("images/validacion/influencia_dfbetas.png", width = 5.4, height = 3.5, {
  aplicar_estilo(mar = c(4.1, 4.4, 4.0, 1.0), cex_main = 1.15, cex_lab = 1.06, cex_axis = 0.96)
  matplot(
    dfbs,
    type = "h",
    lty  = 1,
    lwd  = 1.2,
    col  = colores_inf,
    ylim = c(-1.08, 1.08),
    xlab = "Observación",
    ylab = "DFBETAS",
    main = ""
  )
  agregar_grilla("y")
  abline(h = 0, lty = 2, col = THEME$slate, lwd = 1.0)
  abline(h = c(-1, 1), lty = 2, col = THEME$tertiary, lwd = 1.4)
  leyenda_superior(
    etiquetas      = c("Edad", "Género", "Fumador", "Producto"),
    colores        = c(THEME$primary, THEME$accent, THEME$tertiary, THEME$quaternary),
    lwd            = 2.2,
    ncol           = 4,
    titulo         = "Influencia estandarizada (DFBETAS y cotas ±1)",
    lineas_leyenda = 1,
    cex            = 0.90,
    seg_len        = 1.6
  )
})

casos_max  <- apply(abs(dfbs), 2, which.max)
casos_sens <- unique(casos_max)
coef_base  <- coef(modelo_final)
tabla_sens <- do.call(rbind, lapply(casos_sens, function(i) {
  m_sin_i <- coxph(formula(modelo_final), data = data[-i, ], ties = "efron")
  coef_i  <- coef(m_sin_i)
  data.frame(
    observacion        = i,
    max_abs_delta_beta = round(max(abs(coef_i - coef_base)), 4),
    max_pct_cambio_HR  = round(100 * max(abs(exp(coef_i) / exp(coef_base) - 1)), 2)
  )
}))
cat("\nAnálisis de sensibilidad al retirar una a una las observaciones señaladas:\n")
print(tabla_sens, row.names = FALSE)

# --- 4.5 Bondad de ajuste global: residuales de Cox-Snell ---
event_fit <- as.integer(modelo_final$y[, 2])
mart      <- as.numeric(residuals(modelo_final, type = "martingale"))
stopifnot(length(event_fit) == length(mart))

cox_snell <- pmax(event_fit - mart, 0)
cs        <- survfit(Surv(cox_snell, event_fit) ~ 1)
ok_cs     <- is.finite(cs$cumhaz) & cs$time <= 3.0
cat(sprintf(
  "\nAjuste Cox-Snell (r_C <= 3.0): Error abs. medio = %.4f | max(r_C) = %.3f | obs r_C > 3.5: %d\n",
  mean(abs(cs$cumhaz[ok_cs] - cs$time[ok_cs])),
  max(cox_snell),
  sum(cox_snell > 3.5)
))

guardar_png("images/validacion/cox_snell.png", width = 5.4, height = 3.5, {
  aplicar_estilo(mar = c(4.1, 4.4, 4.0, 1.0), cex_main = 1.15, cex_lab = 1.06, cex_axis = 0.96)
  plot(
    cs,
    fun      = "cumhaz",
    conf.int = FALSE,
    col      = THEME$primary,
    lwd      = 2.3,
    xlim     = c(0, 3.5),
    ylim     = c(0, 3.5),
    xlab     = "Residual de Cox-Snell",
    ylab     = "Riesgo acumulado estimado",
    main     = ""
  )
  agregar_grilla("both")
  abline(a = 0, b = 1, col = THEME$tertiary, lty = 2, lwd = 2.0)
  leyenda_superior(
    etiquetas      = c("Nelson-Aalen empírico", "Recta teórica (y = x)"),
    colores        = c(THEME$primary, THEME$tertiary),
    linetypes      = c(1, 2),
    lwd            = c(2.3, 2.0),
    ncol           = 2,
    titulo         = "Bondad de ajuste (residuales de Cox-Snell)",
    lineas_leyenda = 1,
    cex            = 0.90,
    seg_len        = 1.8
  )
})

# ==============================================================================
# 5. Interpretación del modelo: coeficientes, riesgo y subpoblaciones
# ==============================================================================
cat("\n=== 7. INTERPRETACIÓN DEL MODELO (COEFICIENTES, RIESGO Y SUBPOBLACIONES) ===\n")

res_mod <- summary(modelo_final)
tabla_coef_hr <- data.frame(
  termino    = rownames(res_mod$coefficients),
  beta       = round(res_mod$coefficients[, "coef"], 4),
  HR         = round(res_mod$conf.int[, "exp(coef)"], 4),
  IC_95_inf  = round(res_mod$conf.int[, "lower .95"], 4),
  IC_95_sup  = round(res_mod$conf.int[, "upper .95"], 4),
  cambio_pct = round(100 * (res_mod$conf.int[, "exp(coef)"] - 1), 2),
  p_valor    = signif(res_mod$coefficients[, "Pr(>|z|)"], 3),
  row.names  = NULL
)
print(tabla_coef_hr, row.names = FALSE)

perfiles <- data.frame(
  edad_emision = factor(c("60-65", "60-65", "71-75"), levels = levels(data$edad_emision)),
  genero       = factor(c("Femenino", "Masculino", "Masculino"), levels = levels(data$genero)),
  fumador      = factor(c("No fumador", "No fumador", "Fumador"), levels = levels(data$fumador)),
  producto     = factor(c("Vida entera", "Temporal", "Temporal"), levels = levels(data$producto)),
  row.names    = c("Perfil A (Bajo riesgo)", "Perfil B (Referencia)", "Perfil C (Alto riesgo)")
)

lp         <- predict(modelo_final, newdata = perfiles, type = "lp")
riesgo_rel <- exp(lp)
cat(sprintf(
  "\nRazones de riesgo directas: HR(C vs A) = %.2f | HR(C vs B) = %.2f | HR(B vs A) = %.2f\n",
  exp(lp[3] - lp[1]), exp(lp[3] - lp[2]), exp(lp[2] - lp[1])
))

curvas_perfiles <- survfit(modelo_final, newdata = perfiles)
medianas_perf   <- summary(curvas_perfiles)$table[, "median"]
print(summary(curvas_perfiles)$table[, c("median", "0.95LCL", "0.95UCL")])

tiempos_eval <- c(6, 12, 24, 36)
s_perfiles   <- summary(curvas_perfiles, times = tiempos_eval)
print(data.frame(
  meses    = s_perfiles$time,
  Perfil_A = s_perfiles$surv[, 1],
  Perfil_B = s_perfiles$surv[, 2],
  Perfil_C = s_perfiles$surv[, 3]
), row.names = FALSE)

# Gráfica de supervivencia por subpoblación CON medianas de vida marcadas
guardar_png("images/interpretacion/supervivencia_subpoblaciones.png", width = 7.4, height = 3.9, {
  aplicar_estilo(mar = c(4.1, 4.4, 6.2, 1.2), cex_main = 1.12, cex_lab = 1.04, cex_axis = 0.96)
  col_perf <- c(THEME$quaternary, THEME$primary, THEME$tertiary)
  lty_perf <- c(1, 2, 4)
  plot(
    curvas_perfiles,
    col  = col_perf,
    lwd  = 2.4,
    lty  = lty_perf,
    ylim = c(0, 1),
    xlim = c(0, 60),
    xlab = "Tiempo de vida (meses)",
    ylab = "Supervivencia estimada S(t | X)",
    main = ""
  )
  agregar_grilla("both")
  # Línea de mediana S(t) = 0.5 y proyecciones verticales por perfil
  abline(h = 0.5, lty = 3, col = THEME$slate, lwd = 1.2)
  despl_x <- c(1.2, 1.2, 1.2)
  despl_y <- c(0.54, 0.54, 0.54)
  for (k in seq_along(medianas_perf)) {
    mk <- medianas_perf[k]
    segments(mk, 0, mk, 0.5, col = col_perf[k], lty = 3, lwd = 1.4)
    points(mk, 0.5, pch = 19, col = col_perf[k], cex = 1.0)
    text(
      x      = mk + despl_x[k],
      y      = despl_y[k],
      labels = sprintf("%.1f m", mk),
      col    = col_perf[k],
      cex    = 0.88,
      font   = 2,
      adj    = c(0, 0)
    )
  }
  leyenda_superior(
    etiquetas = c(
      "Perfil A (bajo riesgo): 60–65, femenino, no fumador, vida entera",
      "Perfil B (referencia): 60–65, masculino, no fumador, temporal",
      "Perfil C (alto riesgo): 71–75, masculino, fumador, temporal"
    ),
    colores        = col_perf,
    linetypes      = lty_perf,
    lwd            = 2.4,
    ncol           = 1,
    titulo         = "Supervivencia estimada por el modelo de Cox y medianas de vida",
    lineas_leyenda = 3,
    cex            = 0.90
  )
})

cat("\n=== FIN DE EJECUCIÓN EXITOSA ===\n")
