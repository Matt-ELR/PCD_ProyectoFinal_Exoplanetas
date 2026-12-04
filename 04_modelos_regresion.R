
# ============================================================
# PROYECTO FINAL: RELACION MASA-RADIO DE EXOPLANETAS
# Archivo: 04_modelos_regresion.R
# Descripcion: Ajuste y comparacion de modelos de regresion
# ============================================================


# 1. CONFIGURACION DEL PROYECTO -------------------------------

directorio_proyecto <- "."
directorio_resultados <- file.path(
  directorio_proyecto,
  "resultados"
)

directorio_graficas <- file.path(
  directorio_resultados,
  "graficas"
)

archivo_entrada <- file.path(
  directorio_resultados,
  "exoplanetas_limpios.csv"
)

if (!file.exists(archivo_entrada)) {
  stop(
    "ERROR: No se encontro exoplanetas_limpios.csv. ",
    "Ejecuta primero 02_limpieza.R."
  )
}

if (!dir.exists(directorio_graficas)) {
  dir.create(directorio_graficas, recursive = TRUE)
}


# 2. CARGA DE LIBRERIAS ----------------------------------------

paquetes <- c("readr", "dplyr", "ggplot2")

for (paquete in paquetes) {
  if (!requireNamespace(paquete, quietly = TRUE)) {
    install.packages(paquete)
  }
}

library(readr)
library(dplyr)
library(ggplot2)


# 3. IMPORTACION Y PREPARACION --------------------------------

exoplanetas <- read_csv(
  archivo_entrada,
  show_col_types = FALSE
)

# Conservar las variables necesarias para la regresion
datos <- exoplanetas |>
  select(pl_bmasse, pl_rade) |>
  filter(
    is.finite(pl_bmasse),
    is.finite(pl_rade),
    pl_bmasse > 0,
    pl_rade > 0
  )

cat("\n========================================\n")
cat("MODELOS DE REGRESION MASA-RADIO\n")
cat("========================================\n")

cat("Registros utilizados:", nrow(datos), "\n")


# 4. DEFINICION DE LOS MODELOS -------------------------------

# Modelo 1: regresion lineal
ajustar_lineal <- function(datos) {
  lm(
    pl_rade ~ pl_bmasse,
    data = datos
  )
}

# Modelo 2: regresion lineal en escala log-log
ajustar_logaritmico <- function(datos) {
  lm(
    log(pl_rade) ~ log(pl_bmasse),
    data = datos
  )
}

# Modelo 3: regresion polinomica en escala log-log
ajustar_polinomico <- function(datos) {
  lm(
    log(pl_rade) ~
      log(pl_bmasse) +
      I(log(pl_bmasse)^2),
    data = datos
  )
}


# 5. FUNCION DE PREDICCION ------------------------------------

predecir_modelo <- function(modelo, nuevos_datos, tipo) {
  
  prediccion <- predict(
    modelo,
    newdata = nuevos_datos
  )
  
  # Los modelos logaritmicos deben regresar
  # las predicciones a la escala original
  
  if (tipo == "logaritmico" ||
      tipo == "polinomico") {
    prediccion <- exp(prediccion)
  }
  
  return(as.numeric(prediccion))
}


# 6. VALIDACION CRUZADA DE 5 PARTICIONES ----------------------

set.seed(123)

calcular_cv <- function(datos, tipo, k = 5) {
  
  n <- nrow(datos)
  
  # Asignar aleatoriamente cada observacion a un grupo
  grupos <- sample(
    rep(1:k, length.out = n)
  )
  
  errores <- numeric(n)
  
  for (i in 1:k) {
    
    entrenamiento <- datos[grupos != i, ]
    prueba <- datos[grupos == i, ]
    
    # Ajustar el modelo correspondiente
    if (tipo == "lineal") {
      modelo <- ajustar_lineal(entrenamiento)
      
    } else if (tipo == "logaritmico") {
      modelo <- ajustar_logaritmico(entrenamiento)
      
    } else if (tipo == "polinomico") {
      modelo <- ajustar_polinomico(entrenamiento)
    }
    
    # Predecir sobre los datos de prueba
    predicciones <- predecir_modelo(
      modelo,
      prueba,
      tipo
    )
    
    # Calcular errores en la escala original del radio
    errores[grupos == i] <-
      prueba$pl_rade - predicciones
  }
  
  rmse <- sqrt(mean(errores^2))
  
  return(rmse)
}


# 7. COMPARACION DE LOS TRES MODELOS --------------------------

cat("\n----------------------------------------\n")
cat("VALIDACION CRUZADA (5 PARTICIONES)\n")
cat("----------------------------------------\n")

rmse_lineal <- calcular_cv(
  datos,
  "lineal"
)

rmse_logaritmico <- calcular_cv(
  datos,
  "logaritmico"
)

rmse_polinomico <- calcular_cv(
  datos,
  "polinomico"
)

comparacion <- data.frame(
  modelo = c(
    "Lineal",
    "Logaritmico",
    "Polinomico log-log"
  ),
  RMSE = c(
    rmse_lineal,
    rmse_logaritmico,
    rmse_polinomico
  )
) |>
  arrange(RMSE)

print(comparacion)

mejor_modelo <- comparacion$modelo[1]

cat("\nModelo con menor RMSE:",
    mejor_modelo, "\n")


# 8. AJUSTE FINAL CON TODOS LOS DATOS -------------------------

modelo_lineal <- ajustar_lineal(datos)

modelo_logaritmico <- ajustar_logaritmico(datos)

modelo_polinomico <- ajustar_polinomico(datos)

cat("\n----------------------------------------\n")
cat("RESUMEN DE LOS MODELOS AJUSTADOS\n")
cat("----------------------------------------\n")

cat("\nMODELO LINEAL:\n")
print(summary(modelo_lineal))

cat("\nMODELO LOGARITMICO:\n")
print(summary(modelo_logaritmico))

cat("\nMODELO POLINOMICO LOG-LOG:\n")
print(summary(modelo_polinomico))


# 9. GRAFICAS DE LOS MODELOS ----------------------------------

# Crear valores de masa para generar las curvas
rejilla <- data.frame(
  pl_bmasse = exp(
    seq(
      log(min(datos$pl_bmasse)),
      log(max(datos$pl_bmasse)),
      length.out = 300
    )
  )
)

predicciones <- data.frame(
  masa = rejilla$pl_bmasse,
  Lineal = predecir_modelo(
    modelo_lineal, rejilla, "lineal"
  ),
  Logaritmico = predecir_modelo(
    modelo_logaritmico, rejilla, "logaritmico"
  ),
  Polinomico = predecir_modelo(
    modelo_polinomico, rejilla, "polinomico"
  )
)

# Grafica del modelo lineal
grafica_lineal <- ggplot(
  datos,
  aes(x = pl_bmasse, y = pl_rade)
) +
  geom_point(alpha = 0.25, color = "gray40") +
  geom_line(
    data = predicciones,
    aes(x = masa, y = Lineal),
    color = "blue",
    linewidth = 1
  ) +
  labs(
    title = "Modelo de regresion lineal",
    x = "Masa (masas terrestres)",
    y = "Radio (radios terrestres)"
  ) +
  theme_minimal()

# Grafica del modelo logaritmico
grafica_logaritmica <- ggplot(
  datos,
  aes(x = pl_bmasse, y = pl_rade)
) +
  geom_point(alpha = 0.25, color = "gray40") +
  geom_line(
    data = predicciones,
    aes(x = masa, y = Logaritmico),
    color = "darkgreen",
    linewidth = 1
  ) +
  scale_x_log10() +
  scale_y_log10() +
  labs(
    title = "Modelo de regresion logaritmica",
    x = "Masa (escala log10)",
    y = "Radio (escala log10)"
  ) +
  theme_minimal()

# Grafica del modelo polinomico
grafica_polinomica <- ggplot(
  datos,
  aes(x = pl_bmasse, y = pl_rade)
) +
  geom_point(alpha = 0.25, color = "gray40") +
  geom_line(
    data = predicciones,
    aes(x = masa, y = Polinomico),
    color = "darkred",
    linewidth = 1
  ) +
  scale_x_log10() +
  scale_y_log10() +
  labs(
    title = "Modelo polinomico en escala log-log",
    x = "Masa (escala log10)",
    y = "Radio (escala log10)"
  ) +
  theme_minimal()


# Mostrar graficas
print(grafica_lineal)
print(grafica_logaritmica)
print(grafica_polinomica)

# Guardar graficas
ggsave(
  file.path(directorio_graficas, "modelo_lineal.png"),
  grafica_lineal,
  width = 8,
  height = 6
)

ggsave(
  file.path(directorio_graficas, "modelo_logaritmico.png"),
  grafica_logaritmica,
  width = 8,
  height = 6
)

ggsave(
  file.path(directorio_graficas, "modelo_polinomico.png"),
  grafica_polinomica,
  width = 8,
  height = 6
)


# 10. MODELOS POR INTERVALOS DE MASA --------------------------

cat("\n----------------------------------------\n")
cat("MODELOS POR INTERVALOS DE MASA\n")
cat("----------------------------------------\n")

# Dividir los datos en tres grupos de tamaño similar
# usando los terciles de la masa

limites <- quantile(
  datos$pl_bmasse,
  probs = c(0, 1/3, 2/3, 1),
  na.rm = TRUE
)

# Evitar intervalos repetidos
limites <- unique(as.numeric(limites))

if (length(limites) != 4) {
  stop(
    "No fue posible crear tres intervalos distintos de masa."
  )
}

datos$intervalo_masa <- cut(
  datos$pl_bmasse,
  breaks = limites,
  include.lowest = TRUE,
  labels = c(
    "Masa baja",
    "Masa intermedia",
    "Masa alta"
  )
)

resultados_intervalos <- data.frame()

for (intervalo in levels(datos$intervalo_masa)) {
  
  datos_intervalo <- datos |>
    filter(intervalo_masa == intervalo) |>
    select(pl_bmasse, pl_rade)
  
  # Comparar los modelos dentro de cada intervalo
  rmse_lin <- calcular_cv(
    datos_intervalo,
    "lineal"
  )
  
  rmse_log <- calcular_cv(
    datos_intervalo,
    "logaritmico"
  )
  
  rmse_poly <- calcular_cv(
    datos_intervalo,
    "polinomico"
  )
  
  resultados_intervalos <- rbind(
    resultados_intervalos,
    data.frame(
      intervalo = intervalo,
      registros = nrow(datos_intervalo),
      RMSE_lineal = rmse_lin,
      RMSE_logaritmico = rmse_log,
      RMSE_polinomico = rmse_poly
    )
  )
}

print(resultados_intervalos)


# 11. GRAFICAS DE DIAGNOSTICO ---------------------------------

# Los graficos de diagnostico se generan para el modelo
# polinomico, que trabaja en escala log-log.

png(
  file.path(
    directorio_graficas,
    "diagnostico_modelo_polinomico.png"
  ),
  width = 1000,
  height = 800
)

par(mfrow = c(2, 2))
plot(modelo_polinomico)
dev.off()

par(mfrow = c(1, 1))


# 12. GUARDAR RESULTADOS ---------------------------------------

write_csv(
  comparacion,
  file.path(
    directorio_resultados,
    "comparacion_modelos.csv"
  )
)

write_csv(
  resultados_intervalos,
  file.path(
    directorio_resultados,
    "modelos_por_intervalo.csv"
  )
)

# Guardar los modelos ajustados para utilizarlos posteriormente
saveRDS(
  list(
    lineal = modelo_lineal,
    logaritmico = modelo_logaritmico,
    polinomico = modelo_polinomico
  ),
  file.path(
    directorio_resultados,
    "modelos_regresion.rds"
  )
)


# 13. FINALIZACION ---------------------------------------------

cat("\n========================================\n")
cat("ANALISIS DE REGRESION COMPLETADO\n")
cat("========================================\n")

cat("Mejor modelo segun RMSE:",
    mejor_modelo, "\n")

cat("Resultados guardados en:",
    directorio_resultados, "\n")

cat("Graficas guardadas en:",
    directorio_graficas, "\n")
