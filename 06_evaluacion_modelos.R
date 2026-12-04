
# ========================================
# EVALUACION DE SUPUESTOS Y RESIDUOS
# ========================================

library(dplyr)
library(ggplot2)
library(readr)

cat("========================================\n")
cat("EVALUACION DE MODELOS DE REGRESION\n")
cat("========================================\n\n")

# 1. Cargar datos y modelos
datos <- read_csv(
  "./resultados/exoplanetas_limpios.csv",
  show_col_types = FALSE
) %>%
  mutate(id_registro = row_number())

datos_A <- datos %>%
  filter(
    pl_bmasselim == 0,
    pl_radelim == 0
  )

datos_B <- datos_A %>%
  filter(
    incertidumbres_completas == TRUE,
    alta_incertidumbre == FALSE
  )

modelo_A <- readRDS(
  "./resultados/modelo_pol_A.rds"
)

modelo_B <- readRDS(
  "./resultados/modelo_pol_B.rds"
)

# 2. Funcion para evaluar cada modelo
evaluar_modelo <- function(modelo, datos, nombre) {
  
  residuos <- residuals(modelo)
  ajustados <- fitted(modelo)
  residuos_est <- rstandard(modelo)
  
  n <- nrow(datos)
  p <- length(coef(modelo))
  
  cooks <- cooks.distance(modelo)
  leverage <- hatvalues(modelo)
  
  # Prueba de normalidad
  # Shapiro-Wilk admite entre 3 y 5000 observaciones
  set.seed(123)
  
  muestra_residuos <- if (length(residuos) > 5000) {
    sample(residuos, 5000)
  } else {
    residuos
  }
  
  prueba_shapiro <- shapiro.test(muestra_residuos)
  
  # Prueba de homocedasticidad
  if (requireNamespace("lmtest", quietly = TRUE)) {
    prueba_bp <- lmtest::bptest(modelo)
    bp_estadistico <- unname(prueba_bp$statistic)
    bp_pvalor <- prueba_bp$p.value
  } else {
    bp_estadistico <- NA
    bp_pvalor <- NA
  }
  
  # Umbrales orientativos para detectar observaciones
  # potencialmente influyentes
  umbral_cook <- 4 / n
  umbral_leverage <- 2 * p / n
  
  cat("\n========================================\n")
  cat(nombre, "\n")
  cat("========================================\n")
  
  cat("\nRESIDUOS EN ESCALA LOGARITMICA\n")
  print(summary(residuos))
  
  cat("\nPRUEBA DE NORMALIDAD SHAPIRO-WILK\n")
  print(prueba_shapiro)
  
  cat("\nPRUEBA DE HOMOCEDASTICIDAD BREUSCH-PAGAN\n")
  
  if (!is.na(bp_pvalor)) {
    cat("Estadistico:", bp_estadistico, "\n")
    cat("Valor p:", bp_pvalor, "\n")
  } else {
    cat("No se ejecuto: falta instalar el paquete lmtest.\n")
  }
  
  cat("\nOBSERVACIONES POTENCIALMENTE INFLUYENTES\n")
  cat("Umbral de distancia de Cook:", umbral_cook, "\n")
  cat("Casos sobre el umbral:",
      sum(cooks > umbral_cook), "\n")
  
  cat("\nOBSERVACIONES CON LEVERAGE ELEVADO\n")
  cat("Umbral de leverage:", umbral_leverage, "\n")
  cat("Casos sobre el umbral:",
      sum(leverage > umbral_leverage), "\n")
  
  cat("\nCORRELACION ENTRE AJUSTADOS Y RESIDUOS\n")
  cat("Correlacion:",
      cor(ajustados, residuos), "\n")
  
  # Guardar tabla de diagnosticos por observacion
  diagnosticos <- data.frame(
    residuo = residuos,
    residuo_estandarizado = residuos_est,
    valor_ajustado = ajustados,
    distancia_cook = cooks,
    leverage = leverage
  )
  
  write_csv(
    diagnosticos,
    paste0(
      "./resultados/diagnosticos_",
      nombre,
      ".csv"
    )
  )
  
  # Graficas diagnosticas estandar de lm
  pdf(
    paste0(
      "./resultados/graficas/graficas_diagnostico_",
      nombre,
      ".pdf"
    ),
    width = 10,
    height = 8
  )
  
  par(mfrow = c(2, 2))
  plot(modelo)
  dev.off()
  
  # Grafica adicional de residuos estandarizados
  grafica_residuos <- ggplot(
    diagnosticos,
    aes(
      x = valor_ajustado,
      y = residuo_estandarizado
    )
  ) +
    geom_point(alpha = 0.35) +
    geom_hline(
      yintercept = 0,
      linetype = "dashed"
    ) +
    geom_hline(
      yintercept = c(-2, 2),
      linetype = "dotted"
    ) +
    labs(
      title = paste(
        "Residuos estandarizados:",
        nombre
      ),
      x = "Valores ajustados (escala log)",
      y = "Residuos estandarizados"
    ) +
    theme_minimal()
  
  ggsave(
    paste0(
      "./resultados/graficas/residuos_",
      nombre,
      ".png"
    ),
    grafica_residuos,
    width = 8,
    height = 6
  )
  
  # Devolver resumen numerico
  data.frame(
    modelo = nombre,
    n = n,
    shapiro_W = unname(prueba_shapiro$statistic),
    shapiro_p = prueba_shapiro$p.value,
    breusch_pagan = bp_estadistico,
    breusch_pagan_p = bp_pvalor,
    cook_sobre_umbral = sum(cooks > umbral_cook),
    leverage_sobre_umbral = sum(
      leverage > umbral_leverage
    )
  )
}

# 3. Evaluar ambos escenarios
resultados_A <- evaluar_modelo(
  modelo_A,
  datos_A,
  "escenario_A"
)

resultados_B <- evaluar_modelo(
  modelo_B,
  datos_B,
  "escenario_B"
)

# 4. Resumen comparativo
resultados_diagnostico <- bind_rows(
  resultados_A,
  resultados_B
)

cat("\n========================================\n")
cat("RESUMEN COMPARATIVO DE DIAGNOSTICOS\n")
cat("========================================\n")

print(resultados_diagnostico)

write_csv(
  resultados_diagnostico,
  "./resultados/resumen_diagnosticos.csv"
)

cat("\n========================================\n")
cat("EVALUACION COMPLETADA\n")
cat("Archivos generados:\n")
cat("- resumen_diagnosticos.csv\n")
cat("- diagnosticos_escenario_A.csv\n")
cat("- diagnosticos_escenario_B.csv\n")
cat("- graficas_diagnostico_escenario_A.pdf\n")
cat("- graficas_diagnostico_escenario_B.pdf\n")
cat("- residuos_escenario_A.png\n")
cat("- residuos_escenario_B.png\n")
cat("========================================\n")
