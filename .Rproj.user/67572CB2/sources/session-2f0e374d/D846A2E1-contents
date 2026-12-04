
# ============================================================
# PROYECTO FINAL: RELACION MASA-RADIO DE EXOPLANETAS
# Archivo: 02_limpieza.R
# Descripcion: Limpieza y revision de incertidumbres
# ============================================================


# 1. CONFIGURACION DEL PROYECTO -------------------------------

directorio_proyecto <- "."
directorio_resultados <- file.path(
  directorio_proyecto,
  "resultados"
)

archivo_entrada <- file.path(
  directorio_resultados,
  "exoplanetas_original.csv"
)

archivo_salida <- file.path(
  directorio_resultados,
  "exoplanetas_limpios.csv"
)

if (!file.exists(archivo_entrada)) {
  stop(
    "ERROR: No se encontro exoplanetas_original.csv. ",
    "Ejecuta primero 01_obtencion.R."
  )
}


# 2. CARGA DE LIBRERIAS ----------------------------------------

paquetes <- c("readr", "dplyr")

for (paquete in paquetes) {
  if (!requireNamespace(paquete, quietly = TRUE)) {
    install.packages(paquete)
  }
}

library(readr)
library(dplyr)


# 3. IMPORTACION DE LOS DATOS ---------------------------------

exoplanetas <- read_csv(
  archivo_entrada,
  na = c("", "NA", "NaN", "null"),
  show_col_types = FALSE
)

cat("\n========================================\n")
cat("INICIO DEL PROCESO DE LIMPIEZA\n")
cat("========================================\n")

cat("Registros originales:", nrow(exoplanetas), "\n")
cat("Variables originales:", ncol(exoplanetas), "\n")


# 4. VERIFICACION DE COLUMNAS ---------------------------------

columnas_necesarias <- c(
  "pl_name",
  "hostname",
  "pl_rade",
  "pl_bmasse",
  "pl_bmassprov",
  "pl_radeerr1",
  "pl_radeerr2",
  "pl_bmasseerr1",
  "pl_bmasseerr2",
  "pl_radelim",
  "pl_bmasselim"
)

columnas_faltantes <- setdiff(
  columnas_necesarias,
  names(exoplanetas)
)

if (length(columnas_faltantes) > 0) {
  stop(
    paste(
      "ERROR: Faltan las siguientes columnas:",
      paste(columnas_faltantes, collapse = ", ")
    )
  )
}


# 5. REVISION DE VALORES FALTANTES -----------------------------

cat("\n----------------------------------------\n")
cat("VALORES FALTANTES POR VARIABLE\n")
cat("----------------------------------------\n")

faltantes <- data.frame(
  variable = names(exoplanetas),
  cantidad = colSums(is.na(exoplanetas)),
  porcentaje = round(
    colMeans(is.na(exoplanetas)) * 100,
    2
  )
)

print(faltantes)


# 6. ELIMINACION DE REGISTROS DUPLICADOS ----------------------

registros_originales <- nrow(exoplanetas)

exoplanetas <- exoplanetas |>
  distinct()

registros_duplicados <- registros_originales -
  nrow(exoplanetas)

cat("\nRegistros duplicados eliminados:",
    registros_duplicados, "\n")


# 7. FILTRADO DE MASA Y RADIO ----------------------------------

registros_antes_filtro <- nrow(exoplanetas)

exoplanetas_limpios <- exoplanetas |>
  filter(
    !is.na(pl_bmasse),
    !is.na(pl_rade),
    is.finite(pl_bmasse),
    is.finite(pl_rade),
    pl_bmasse > 0,
    pl_rade > 0
  )

registros_eliminados <- registros_antes_filtro -
  nrow(exoplanetas_limpios)

cat("\nRegistros eliminados por masa o radio:",
    registros_eliminados, "\n")

cat("Registros con masa y radio validos:",
    nrow(exoplanetas_limpios), "\n")


# 8. CALCULO DE INCERTIDUMBRES RELATIVAS -----------------------

# Para el calculo se utiliza el mayor valor absoluto
# entre la incertidumbre positiva y negativa.

# La incertidumbre relativa se calcula solamente cuando
# ambas mediciones de error estan disponibles.

exoplanetas_limpios <- exoplanetas_limpios |>
  mutate(
    
    # Incertidumbre relativa de masa
    incertidumbre_masa = if_else(
      !is.na(pl_bmasseerr1) &
        !is.na(pl_bmasseerr2),
      pmax(
        abs(pl_bmasseerr1),
        abs(pl_bmasseerr2)
      ) / pl_bmasse,
      NA_real_
    ),
    
    # Incertidumbre relativa de radio
    incertidumbre_radio = if_else(
      !is.na(pl_radeerr1) &
        !is.na(pl_radeerr2),
      pmax(
        abs(pl_radeerr1),
        abs(pl_radeerr2)
      ) / pl_rade,
      NA_real_
    ),
    
    # Verificar disponibilidad de las cuatro incertidumbres
    incertidumbres_completas =
      !is.na(pl_bmasseerr1) &
      !is.na(pl_bmasseerr2) &
      !is.na(pl_radeerr1) &
      !is.na(pl_radeerr2),
    
    # Clasificar disponibilidad
    estado_incertidumbre = case_when(
      incertidumbres_completas ~ "COMPLETA",
      
      (
        !is.na(pl_bmasseerr1) |
          !is.na(pl_bmasseerr2) |
          !is.na(pl_radeerr1) |
          !is.na(pl_radeerr2)
      ) ~ "INCOMPLETA",
      
      TRUE ~ "NO REPORTADA"
    )
  )


# 9. CLASIFICACION DE ALTA INCERTIDUMBRE -----------------------

# Umbral operativo del proyecto:
# Se considera alta incertidumbre cuando el error
# relativo maximo supera el 50 % en masa o radio.

umbral_incertidumbre <- 0.50

exoplanetas_limpios <- exoplanetas_limpios |>
  mutate(
    
    alta_incertidumbre = case_when(
      
      !incertidumbres_completas ~ NA,
      
      incertidumbre_masa > umbral_incertidumbre |
        incertidumbre_radio > umbral_incertidumbre ~ TRUE,
      
      TRUE ~ FALSE
    ),
    
    clasificacion_incertidumbre = case_when(
      !incertidumbres_completas ~
        "NO EVALUABLE",
      
      alta_incertidumbre ~
        "ALTA INCERTIDUMBRE",
      
      TRUE ~
        "INCERTIDUMBRE NO ALTA"
    )
  )


# 10. RESUMEN DE INCERTIDUMBRES -------------------------------

cat("\n========================================\n")
cat("RESUMEN DE INCERTIDUMBRES\n")
cat("========================================\n")

cat("\nDisponibilidad de incertidumbres:\n")

print(
  exoplanetas_limpios |>
    count(estado_incertidumbre)
)

cat("\nClasificacion de incertidumbres:\n")

print(
  exoplanetas_limpios |>
    count(clasificacion_incertidumbre)
)

cat("\nResumen de incertidumbre relativa de masa:\n")
print(
  summary(exoplanetas_limpios$incertidumbre_masa)
)

cat("\nResumen de incertidumbre relativa de radio:\n")
print(
  summary(exoplanetas_limpios$incertidumbre_radio)
)


# 11. REVISION DE INDICADORES DE LIMITES ----------------------

cat("\n----------------------------------------\n")
cat("INDICADORES DE LIMITES DE MEDICION\n")
cat("----------------------------------------\n")

cat("Valores de pl_bmasselim:\n")
print(table(
  exoplanetas_limpios$pl_bmasselim,
  useNA = "ifany"
))

cat("\nValores de pl_radelim:\n")
print(table(
  exoplanetas_limpios$pl_radelim,
  useNA = "ifany"
))

# Se conservan estos indicadores sin interpretarlos
# como mediciones simetricas o detecciones exactas.


# 12. RESUMEN GENERAL DE LIMPIEZA ------------------------------

cat("\n========================================\n")
cat("RESUMEN DE LIMPIEZA\n")
cat("========================================\n")

cat("Registros originales:", registros_originales, "\n")
cat("Duplicados eliminados:", registros_duplicados, "\n")
cat("Registros eliminados por masa o radio:",
    registros_eliminados, "\n")
cat("Registros finales:", nrow(exoplanetas_limpios), "\n")

cat(
  "Porcentaje conservado:",
  round(
    nrow(exoplanetas_limpios) /
      registros_originales * 100,
    2
  ),
  "%\n"
)


# 13. COMPROBACION FINAL ---------------------------------------

cat("\n----------------------------------------\n")
cat("COMPROBACION DEL CONJUNTO LIMPIO\n")
cat("----------------------------------------\n")

cat("Valores faltantes en masa:",
    sum(is.na(exoplanetas_limpios$pl_bmasse)), "\n")

cat("Valores faltantes en radio:",
    sum(is.na(exoplanetas_limpios$pl_rade)), "\n")

cat("Masas no positivas:",
    sum(exoplanetas_limpios$pl_bmasse <= 0), "\n")

cat("Radios no positivos:",
    sum(exoplanetas_limpios$pl_rade <= 0), "\n")

cat("\nResumen estadistico de masa y radio:\n")

print(
  summary(
    exoplanetas_limpios |>
      select(pl_bmasse, pl_rade)
  )
)


# 14. GUARDAR RESULTADOS ---------------------------------------

write_csv(
  exoplanetas_limpios,
  archivo_salida
)

write_csv(
  faltantes,
  file.path(
    directorio_resultados,
    "faltantes_datos.csv"
  )
)

cat("\n========================================\n")
cat("PROCESO DE LIMPIEZA COMPLETADO\n")
cat("Archivo generado:", archivo_salida, "\n")
cat("========================================\n")
