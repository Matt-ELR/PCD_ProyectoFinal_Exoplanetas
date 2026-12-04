
# ============================================================
# PROYECTO FINAL: RELACION MASA-RADIO DE EXOPLANETAS
# Archivo: 05_clustering.R
# Descripcion: Agrupamiento de exoplanetas mediante k-means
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

paquetes <- c("readr", "dplyr", "ggplot2", "cluster")

for (paquete in paquetes) {
  if (!requireNamespace(paquete, quietly = TRUE)) {
    install.packages(paquete)
  }
}

library(readr)
library(dplyr)
library(ggplot2)
library(cluster)


# 3. IMPORTACION Y PREPARACION --------------------------------

exoplanetas <- read_csv(
  archivo_entrada,
  show_col_types = FALSE
)

datos <- exoplanetas |>
  filter(
    is.finite(pl_bmasse),
    is.finite(pl_rade),
    pl_bmasse > 0,
    pl_rade > 0
  ) |>
  select(
    pl_name,
    hostname,
    pl_bmasse,
    pl_rade
  )

cat("\n========================================\n")
cat("AGRUPAMIENTO DE EXOPLANETAS: K-MEANS\n")
cat("========================================\n")

cat("Registros utilizados:", nrow(datos), "\n")


# 4. TRANSFORMACION LOGARITMICA -------------------------------

# La transformacion reduce la asimetria de las variables
# y permite trabajar con diferentes ordenes de magnitud.

variables_log <- data.frame(
  log_masa = log(datos$pl_bmasse),
  log_radio = log(datos$pl_rade)
)

# Estandarizar para que ambas variables tengan
# media cero y desviacion estandar uno.

datos_escalados <- scale(variables_log)

cat("\nVariables utilizadas para el agrupamiento:\n")
cat("- Logaritmo de la masa\n")
cat("- Logaritmo del radio\n")
cat("- Ambas variables estandarizadas\n")


# 5. SELECCION DE LA CANTIDAD DE GRUPOS ------------------------

# Se evaluaran valores de k entre 2 y 6.
# La silueta se calcula sobre una muestra para reducir
# el costo de memoria y procesamiento.

set.seed(123)

tamano_muestra <- min(2000, nrow(datos_escalados))

indices_muestra <- sample(
  seq_len(nrow(datos_escalados)),
  tamano_muestra
)

muestra_escalada <- datos_escalados[
  indices_muestra,
  ,
  drop = FALSE
]

distancias_muestra <- dist(muestra_escalada)

resultados_silueta <- data.frame(
  k = integer(),
  silueta_promedio = numeric()
)

modelos <- list()

cat("\n----------------------------------------\n")
cat("EVALUACION DE CANTIDAD DE GRUPOS\n")
cat("----------------------------------------\n")

for (k in 2:6) {
  
  set.seed(123 + k)
  
  modelo <- kmeans(
    datos_escalados,
    centers = k,
    nstart = 25,
    iter.max = 100
  )
  
  # Calcular silueta utilizando las observaciones
  # seleccionadas de la muestra.
  
  grupos_muestra <- modelo$cluster[
    indices_muestra
  ]
  
  silueta <- silhouette(
    grupos_muestra,
    distancias_muestra
  )
  
  silueta_promedio <- mean(
    silueta[, "sil_width"]
  )
  
  resultados_silueta <- rbind(
    resultados_silueta,
    data.frame(
      k = k,
      silueta_promedio = silueta_promedio
    )
  )
  
  modelos[[as.character(k)]] <- modelo
}

print(resultados_silueta)


# 6. SELECCION DEL MEJOR VALOR DE K ----------------------------

mejor_k <- resultados_silueta$k[
  which.max(resultados_silueta$silueta_promedio)
]

cat("\nCantidad de grupos seleccionada:", mejor_k, "\n")

cat(
  "Coeficiente de silueta promedio:",
  max(resultados_silueta$silueta_promedio),
  "\n"
)


# 7. MODELO FINAL DE K-MEANS -----------------------------------

modelo_final <- modelos[[as.character(mejor_k)]]

datos$grupo <- factor(
  modelo_final$cluster
)

cat("\n----------------------------------------\n")
cat("TAMAÑO DE LOS GRUPOS\n")
cat("----------------------------------------\n")

print(
  as.data.frame(
    table(datos$grupo)
  )
)


# 8. CENTROS DE LOS GRUPOS -------------------------------------

# Los centros originales se recuperan deshaciendo
# la estandarizacion y la transformacion logaritmica.

centros_estandarizados <- modelo_final$centers

centros_log <- sweep(
  centros_estandarizados,
  2,
  attr(datos_escalados, "scaled:scale"),
  "*"
)

centros_log <- sweep(
  centros_log,
  2,
  attr(datos_escalados, "scaled:center"),
  "+"
)

centros_originales <- data.frame(
  grupo = factor(seq_len(mejor_k)),
  masa_centro = exp(centros_log[, "log_masa"]),
  radio_centro = exp(centros_log[, "log_radio"])
)

cat("\n----------------------------------------\n")
cat("CENTROS DE LOS GRUPOS\n")
cat("----------------------------------------\n")

print(centros_originales)


# 9. RESUMEN DESCRIPTIVO POR GRUPO -----------------------------

resumen_grupos <- datos |>
  group_by(grupo) |>
  summarise(
    registros = n(),
    masa_media = mean(pl_bmasse),
    masa_mediana = median(pl_bmasse),
    radio_medio = mean(pl_rade),
    radio_mediano = median(pl_rade),
    .groups = "drop"
  )

cat("\n----------------------------------------\n")
cat("RESUMEN DE LOS GRUPOS\n")
cat("----------------------------------------\n")

print(resumen_grupos)


# 10. GRAFICA DEL COEFICIENTE DE SILUETA -----------------------

grafica_silueta <- ggplot(
  resultados_silueta,
  aes(x = k, y = silueta_promedio)
) +
  geom_line(color = "steelblue", linewidth = 1) +
  geom_point(size = 3, color = "darkred") +
  scale_x_continuous(breaks = 2:6) +
  labs(
    title = "Seleccion de grupos mediante silueta",
    x = "Cantidad de grupos (k)",
    y = "Silueta promedio"
  ) +
  theme_minimal()

print(grafica_silueta)

ggsave(
  file.path(
    directorio_graficas,
    "seleccion_k_silueta.png"
  ),
  grafica_silueta,
  width = 8,
  height = 5
)


# 11. GRAFICA DE LOS GRUPOS ------------------------------------

# Visualizacion en escala logaritmica base 10.

grafica_grupos <- ggplot(
  datos,
  aes(
    x = pl_bmasse,
    y = pl_rade,
    color = grupo
  )
) +
  geom_point(alpha = 0.5, size = 1.5) +
  geom_point(
    data = centros_originales,
    aes(
      x = masa_centro,
      y = radio_centro
    ),
    inherit.aes = FALSE,
    color = "black",
    shape = 8,
    size = 5
  ) +
  scale_x_log10() +
  scale_y_log10() +
  labs(
    title = paste(
      "Agrupamiento de exoplanetas mediante k-means (k =",
      mejor_k, ")"
    ),
    x = "Masa (masas terrestres, escala log10)",
    y = "Radio (radios terrestres, escala log10)",
    color = "Grupo"
  ) +
  theme_minimal()

print(grafica_grupos)

ggsave(
  file.path(
    directorio_graficas,
    "agrupamiento_exoplanetas.png"
  ),
  grafica_grupos,
  width = 9,
  height = 7
)


# 12. GRAFICA DE SILUETA DEL MODELO FINAL ----------------------

silueta_final <- silhouette(
  modelo_final$cluster[indices_muestra],
  distancias_muestra
)

png(
  file.path(
    directorio_graficas,
    "silueta_modelo_final.png"
  ),
  width = 1000,
  height = 800
)

plot(
  silueta_final,
  main = paste(
    "Diagrama de silueta del agrupamiento k-means",
    "(k =", mejor_k, ")"
  )
)

dev.off()


# 13. GUARDAR RESULTADOS ---------------------------------------

write_csv(
  resultados_silueta,
  file.path(
    directorio_resultados,
    "comparacion_silueta.csv"
  )
)

write_csv(
  centros_originales,
  file.path(
    directorio_resultados,
    "centros_grupos.csv"
  )
)

write_csv(
  resumen_grupos,
  file.path(
    directorio_resultados,
    "resumen_grupos.csv"
  )
)

write_csv(
  datos,
  file.path(
    directorio_resultados,
    "exoplanetas_agrupados.csv"
  )
)

saveRDS(
  modelo_final,
  file.path(
    directorio_resultados,
    "modelo_kmeans.rds"
  )
)


# 14. FINALIZACION ---------------------------------------------

cat("\n========================================\n")
cat("AGRUPAMIENTO COMPLETADO\n")
cat("========================================\n")

cat("Cantidad de grupos:", mejor_k, "\n")
cat(
  "Silueta promedio:",
  max(resultados_silueta$silueta_promedio),
  "\n"
)

cat(
  "Resultados guardados en:",
  directorio_resultados,
  "\n"
)

cat(
  "Graficas guardadas en:",
  directorio_graficas,
  "\n"
)
