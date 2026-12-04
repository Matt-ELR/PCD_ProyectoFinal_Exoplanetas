
# ========================================
# COMPARACION DE MODELOS SEGUN INCERTIDUMBRE
# ========================================

library(dplyr)
library(ggplot2)
library(readr)

cat("========================================\n")
cat("COMPARACION DE INCERTIDUMBRE\n")
cat("========================================\n\n")

# 1. Cargar datos limpios
datos <- read_csv(
  "./resultados/exoplanetas_limpios.csv",
  show_col_types = FALSE
) %>%
  mutate(id_registro = row_number())

# 2. Escenario A: todas las mediciones puntuales
datos_A <- datos %>%
  filter(
    pl_bmasselim == 0,
    pl_radelim == 0
  )

# 3. Escenario B: mediciones puntuales con
# incertidumbres completas y no altas
datos_B <- datos_A %>%
  filter(
    incertidumbres_completas == TRUE,
    alta_incertidumbre == FALSE
  )

cat("REGISTROS POR ESCENARIO\n")
cat("----------------------------------------\n")
cat("Escenario A:", nrow(datos_A), "\n")
cat("Escenario B:", nrow(datos_B), "\n")
cat("Registros excluidos por limites:",
    nrow(datos) - nrow(datos_A), "\n")
cat("Registros adicionales excluidos por incertidumbre:",
    nrow(datos_A) - nrow(datos_B), "\n\n")

# 4. Definir el modelo polinomico log-log
formula_modelo <- log(pl_rade) ~
  log(pl_bmasse) + I(log(pl_bmasse)^2)

# 5. Validacion cruzada de cinco particiones
# Los registros de prueba son iguales para ambos escenarios.

set.seed(123)

k <- 5

asignacion <- sample(
  rep(1:k, length.out = nrow(datos_B))
)

datos_B$fold <- asignacion

predicciones <- data.frame()

for (i in 1:k) {
  
  cat("Procesando particion", i, "de", k, "\n")
  
  # Registros de prueba: iguales para A y B
  prueba <- datos_B %>%
    filter(fold == i)
  
  ids_prueba <- prueba$id_registro
  
  # Entrenamiento A: todos los registros puntuales,
  # excepto los utilizados en prueba
  entrenamiento_A <- datos_A %>%
    filter(!id_registro %in% ids_prueba)
  
  # Entrenamiento B: registros de baja incertidumbre,
  # excepto los utilizados en prueba
  entrenamiento_B <- datos_B %>%
    filter(!id_registro %in% ids_prueba)
  
  # Ajustar modelos
  modelo_A <- lm(
    formula_modelo,
    data = entrenamiento_A
  )
  
  modelo_B <- lm(
    formula_modelo,
    data = entrenamiento_B
  )
  
  # Predecir en escala logaritmica y regresar
  # a la escala original del radio
  pred_A <- exp(
    predict(modelo_A, newdata = prueba)
  )
  
  pred_B <- exp(
    predict(modelo_B, newdata = prueba)
  )
  
  # Guardar resultados
  predicciones <- bind_rows(
    predicciones,
    data.frame(
      id_registro = prueba$id_registro,
      fold = i,
      radio_real = prueba$pl_rade,
      radio_predicho = pred_A,
      escenario = "A: Todas las mediciones puntuales"
    ),
    data.frame(
      id_registro = prueba$id_registro,
      fold = i,
      radio_real = prueba$pl_rade,
      radio_predicho = pred_B,
      escenario = "B: Incertidumbre no alta"
    )
  )
}

# 6. Calcular metricas de validacion cruzada
resultados <- predicciones %>%
  group_by(escenario) %>%
  summarise(
    RMSE = sqrt(mean(
      (radio_real - radio_predicho)^2,
      na.rm = TRUE
    )),
    MAE = mean(
      abs(radio_real - radio_predicho),
      na.rm = TRUE
    ),
    observaciones = n(),
    .groups = "drop"
  )

cat("\n========================================\n")
cat("RESULTADOS DE VALIDACION CRUZADA\n")
cat("========================================\n")
print(resultados)

# 7. Ajustar modelos finales con todos los datos
modelo_final_A <- lm(
  formula_modelo,
  data = datos_A
)

modelo_final_B <- lm(
  formula_modelo,
  data = datos_B
)

cat("\n========================================\n")
cat("RESUMEN DE MODELOS FINALES\n")
cat("========================================\n")

cat("\nESCENARIO A\n")
print(summary(modelo_final_A))

cat("\nESCENARIO B\n")
print(summary(modelo_final_B))

# 8. Guardar resultados y modelos
write_csv(
  resultados,
  "./resultados/comparacion_incertidumbre.csv"
)

write_csv(
  predicciones,
  "./resultados/predicciones_incertidumbre.csv"
)

saveRDS(
  modelo_final_A,
  "./resultados/modelo_pol_A.rds"
)

saveRDS(
  modelo_final_B,
  "./resultados/modelo_pol_B.rds"
)

# 9. Grafica de comparacion de errores
grafica <- ggplot(
  resultados,
  aes(x = escenario, y = RMSE)
) +
  geom_col(fill = "steelblue") +
  labs(
    title = "Comparacion del RMSE entre escenarios",
    subtitle = "Validacion cruzada de cinco particiones",
    x = "Escenario",
    y = "RMSE (radios terrestres)"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 15,
      hjust = 1
    )
  )

print(grafica)

ggsave(
  "./resultados/comparacion_RMSE.png",
  grafica,
  width = 9,
  height = 6
)

cat("\n========================================\n")
cat("COMPARACION COMPLETADA\n")
cat("Archivos generados:\n")
cat("- comparacion_incertidumbre.csv\n")
cat("- predicciones_incertidumbre.csv\n")
cat("- modelo_pol_A.rds\n")
cat("- modelo_pol_B.rds\n")
cat("- comparacion_RMSE.png\n")
cat("========================================\n")
