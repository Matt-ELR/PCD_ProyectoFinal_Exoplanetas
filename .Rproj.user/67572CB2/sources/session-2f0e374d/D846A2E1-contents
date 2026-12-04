
# ============================================================
# PROYECTO FINAL: RELACION MASA-RADIO DE EXOPLANETAS
# Archivo: 02_limpieza.R
# Descripcion: Limpieza y validacion de los datos
# Fuente: NASA Exoplanet Archive - PSCompPars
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
    "ERROR: No se encontro el archivo exoplanetas_original.csv. ",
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
  "pl_bmassprov"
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


# 5. REVISION DE DATOS FALTANTES -------------------------------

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

registros_antes_duplicados <- nrow(exoplanetas)

exoplanetas <- exoplanetas |>
  distinct()

registros_duplicados <- registros_antes_duplicados -
  nrow(exoplanetas)

cat("\nRegistros duplicados eliminados:",
    registros_duplicados, "\n")


# 7. REVISION DE MASA Y RADIO ---------------------------------

cat("\n----------------------------------------\n")
cat("REVISION DE MASA Y RADIO\n")
cat("----------------------------------------\n")

cat("Registros sin masa:",
    sum(is.na(exoplanetas$pl_bmasse)), "\n")

cat("Registros sin radio:",
    sum(is.na(exoplanetas$pl_rade)), "\n")

cat("Registros con masa no positiva:",
    sum(
      !is.na(exoplanetas$pl_bmasse) &
        exoplanetas$pl_bmasse <= 0
    ), "\n")

cat("Registros con radio no positivo:",
    sum(
      !is.na(exoplanetas$pl_rade) &
        exoplanetas$pl_rade <= 0
    ), "\n")


# 8. FILTRADO DE OBSERVACIONES -------------------------------

registros_antes_filtro <- nrow(exoplanetas)

exoplanetas_limpios <- exoplanetas |>
  filter(
    !is.na(pl_bmasse),
    !is.na(pl_rade),
    pl_bmasse > 0,
    pl_rade > 0
  )

registros_eliminados <- registros_antes_filtro -
  nrow(exoplanetas_limpios)


# 9. RESUMEN DEL PROCESO ---------------------------------------

cat("\n========================================\n")
cat("RESUMEN DE LIMPIEZA\n")
cat("========================================\n")

cat("Registros originales:",
    registros_antes_duplicados, "\n")

cat("Duplicados eliminados:",
    registros_duplicados, "\n")

cat("Registros antes del filtrado:",
    registros_antes_filtro, "\n")

cat("Registros eliminados por masa o radio:",
    registros_eliminados, "\n")

cat("Registros finales:",
    nrow(exoplanetas_limpios), "\n")

cat("Porcentaje conservado:",
    round(
      nrow(exoplanetas_limpios) /
        registros_antes_duplicados * 100,
      2
    ), "%\n")


# 10. COMPROBACION FINAL ---------------------------------------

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


# 11. GUARDAR DATOS LIMPIOS ------------------------------------

write_csv(
  exoplanetas_limpios,
  archivo_salida
)

cat("\n========================================\n")
cat("PROCESO DE LIMPIEZA COMPLETADO\n")
cat("Archivo generado:", archivo_salida, "\n")
cat("========================================\n")
