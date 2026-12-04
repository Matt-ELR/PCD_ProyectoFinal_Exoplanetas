
# ============================================================
# PROYECTO FINAL: RELACION MASA-RADIO DE EXOPLANETAS
# Archivo: 03_analisis_exploratorio.R
# Descripcion: Analisis exploratorio de los datos
# ============================================================


# 1. CONFIGURACION DEL PROYECTO -------------------------------

directorio_proyecto <- "."
directorio_resultados <- file.path(
  directorio_proyecto,
  "resultados"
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


# 3. IMPORTACION DE LOS DATOS ---------------------------------

exoplanetas <- read_csv(
  archivo_entrada,
  show_col_types = FALSE
)

cat("\n========================================\n")
cat("ANALISIS EXPLORATORIO DE EXOPLANETAS\n")
cat("========================================\n")

cat("Registros:", nrow(exoplanetas), "\n")
cat("Variables:", ncol(exoplanetas), "\n")


# 4. ESTADISTICOS DESCRIPTIVOS --------------------------------

cat("\n----------------------------------------\n")
cat("ESTADISTICOS DESCRIPTIVOS\n")
cat("----------------------------------------\n")

estadisticos <- exoplanetas |>
  summarise(
    masa_media = mean(pl_bmasse),
    masa_mediana = median(pl_bmasse),
    masa_desviacion = sd(pl_bmasse),
    masa_minima = min(pl_bmasse),
    masa_maxima = max(pl_bmasse),
    
    radio_media = mean(pl_rade),
    radio_mediana = median(pl_rade),
    radio_desviacion = sd(pl_rade),
    radio_minimo = min(pl_rade),
    radio_maximo = max(pl_rade)
  )

print(estadisticos)


# 5. IDENTIFICACION DE VALORES ATIPICOS -----------------------

cat("\n----------------------------------------\n")
cat("IDENTIFICACION DE VALORES ATIPICOS\n")
cat("----------------------------------------\n")

# Funcion basada en el criterio de 1.5 veces el RIQ

detectar_atipicos <- function(variable) {
  
  q1 <- quantile(variable, 0.25)
  q3 <- quantile(variable, 0.75)
  
  riq <- q3 - q1
  
  limite_inferior <- q1 - 1.5 * riq
  limite_superior <- q3 + 1.5 * riq
  
  atipicos <- variable[
    variable < limite_inferior |
      variable > limite_superior
  ]
  
  resultado <- data.frame(
    Q1 = as.numeric(q1),
    Q3 = as.numeric(q3),
    RIQ = as.numeric(riq),
    limite_inferior = as.numeric(limite_inferior),
    limite_superior = as.numeric(limite_superior),
    cantidad_atipicos = length(atipicos),
    porcentaje_atipicos = round(
      length(atipicos) / length(variable) * 100,
      2
    )
  )
  
  return(resultado)
}

atipicos_masa <- detectar_atipicos(
  exoplanetas$pl_bmasse
)

atipicos_radio <- detectar_atipicos(
  exoplanetas$pl_rade
)

cat("\nAtipicos en masa:\n")
print(atipicos_masa)

cat("\nAtipicos en radio:\n")
print(atipicos_radio)


# 6. CORRELACIONES ---------------------------------------------

cat("\n----------------------------------------\n")
cat("CORRELACIONES MASA-RADIO\n")
cat("----------------------------------------\n")

correlacion_pearson <- cor(
  exoplanetas$pl_bmasse,
  exoplanetas$pl_rade,
  method = "pearson"
)

correlacion_spearman <- cor(
  exoplanetas$pl_bmasse,
  exoplanetas$pl_rade,
  method = "spearman"
)

cat("Correlacion de Pearson:",
    correlacion_pearson, "\n")

cat("Correlacion de Spearman:",
    correlacion_spearman, "\n")


# 7. PREPARACION DE DIRECTORIO PARA GRAFICAS -------------------

directorio_graficas <- file.path(
  directorio_resultados,
  "graficas"
)

if (!dir.exists(directorio_graficas)) {
  dir.create(
    directorio_graficas,
    recursive = TRUE
  )
}


# 8. HISTOGRAMA DE MASAS ---------------------------------------

grafica_masa <- ggplot(
  exoplanetas,
  aes(x = pl_bmasse)
) +
  geom_histogram(
    bins = 40,
    fill = "steelblue",
    color = "black"
  ) +
  labs(
    title = "Distribucion de la masa de los exoplanetas",
    x = "Masa (masas terrestres)",
    y = "Frecuencia"
  ) +
  theme_minimal()

print(grafica_masa)

ggsave(
  file.path(directorio_graficas, "histograma_masa.png"),
  grafica_masa,
  width = 8,
  height = 5
)


# 9. HISTOGRAMA DE RADIOS --------------------------------------

grafica_radio <- ggplot(
  exoplanetas,
  aes(x = pl_rade)
) +
  geom_histogram(
    bins = 40,
    fill = "darkorange",
    color = "black"
  ) +
  labs(
    title = "Distribucion del radio de los exoplanetas",
    x = "Radio (radios terrestres)",
    y = "Frecuencia"
  ) +
  theme_minimal()

print(grafica_radio)

ggsave(
  file.path(directorio_graficas, "histograma_radio.png"),
  grafica_radio,
  width = 8,
  height = 5
)


# 10. DIAGRAMAS DE CAJA ----------------------------------------

grafica_caja_masa <- ggplot(
  exoplanetas,
  aes(y = pl_bmasse)
) +
  geom_boxplot(fill = "steelblue") +
  labs(
    title = "Diagrama de caja de la masa",
    y = "Masa (masas terrestres)"
  ) +
  theme_minimal()

grafica_caja_radio <- ggplot(
  exoplanetas,
  aes(y = pl_rade)
) +
  geom_boxplot(fill = "darkorange") +
  labs(
    title = "Diagrama de caja del radio",
    y = "Radio (radios terrestres)"
  ) +
  theme_minimal()

print(grafica_caja_masa)
print(grafica_caja_radio)

ggsave(
  file.path(directorio_graficas, "caja_masa.png"),
  grafica_caja_masa,
  width = 6,
  height = 5
)

ggsave(
  file.path(directorio_graficas, "caja_radio.png"),
  grafica_caja_radio,
  width = 6,
  height = 5
)


# 11. DISPERSION MASA-RADIO ------------------------------------

grafica_dispersion <- ggplot(
  exoplanetas,
  aes(x = pl_bmasse, y = pl_rade)
) +
  geom_point(
    alpha = 0.4,
    color = "steelblue"
  ) +
  labs(
    title = "Relacion entre masa y radio de exoplanetas",
    x = "Masa (masas terrestres)",
    y = "Radio (radios terrestres)"
  ) +
  theme_minimal()

print(grafica_dispersion)

ggsave(
  file.path(
    directorio_graficas,
    "dispersion_masa_radio.png"
  ),
  grafica_dispersion,
  width = 8,
  height = 6
)


# 12. DISPERSION CON ESCALAS LOGARITMICAS ----------------------

grafica_logaritmica <- ggplot(
  exoplanetas,
  aes(x = pl_bmasse, y = pl_rade)
) +
  geom_point(
    alpha = 0.4,
    color = "darkred"
  ) +
  scale_x_log10() +
  scale_y_log10() +
  labs(
    title = "Relacion masa-radio en escala logaritmica",
    x = "Masa (masas terrestres, escala log10)",
    y = "Radio (radios terrestres, escala log10)"
  ) +
  theme_minimal()

print(grafica_logaritmica)

ggsave(
  file.path(
    directorio_graficas,
    "dispersion_masa_radio_log.png"
  ),
  grafica_logaritmica,
  width = 8,
  height = 6
)


# 13. GUARDAR RESULTADOS NUMERICOS -----------------------------

write_csv(
  estadisticos,
  file.path(
    directorio_resultados,
    "estadisticos_descriptivos.csv"
  )
)

write_csv(
  atipicos_masa,
  file.path(
    directorio_resultados,
    "atipicos_masa.csv"
  )
)

write_csv(
  atipicos_radio,
  file.path(
    directorio_resultados,
    "atipicos_radio.csv"
  )
)

cat("\n========================================\n")
cat("ANALISIS EXPLORATORIO COMPLETADO\n")
cat("Graficas guardadas en:", directorio_graficas, "\n")
cat("Resultados numericos guardados en:",
    directorio_resultados, "\n")
cat("========================================\n")
