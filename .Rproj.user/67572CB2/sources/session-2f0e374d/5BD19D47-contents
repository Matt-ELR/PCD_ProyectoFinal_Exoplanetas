
# ============================================================
# PROYECTO FINAL: RELACION MASA-RADIO DE EXOPLANETAS
# Archivo: 01_obtencion.R
# Descripcion: Obtencion de datos y sus incertidumbres
# Fuente: NASA Exoplanet Archive - PSCompPars
# ============================================================


# 1. CONFIGURACION DEL PROYECTO -------------------------------

directorio_proyecto <- "."
directorio_datos <- file.path(directorio_proyecto, "datos")
directorio_resultados <- file.path(directorio_proyecto, "resultados")

if (!dir.exists(directorio_datos)) {
  dir.create(directorio_datos, recursive = TRUE)
}

if (!dir.exists(directorio_resultados)) {
  dir.create(directorio_resultados, recursive = TRUE)
}


# 2. CARGA DE LIBRERIAS ----------------------------------------

paquetes <- c("readr", "httr2")

for (paquete in paquetes) {
  if (!requireNamespace(paquete, quietly = TRUE)) {
    install.packages(paquete)
  }
}

library(readr)
library(httr2)


# 3. CONSULTA A NASA EXOPLANET ARCHIVE -------------------------

url_nasa <- "https://exoplanetarchive.ipac.caltech.edu/TAP/sync"

consulta <- paste(
  "SELECT",
  "pl_name,",
  "hostname,",
  "pl_orbper,",
  "pl_orbsmax,",
  "pl_rade,",
  "pl_radeerr1,",
  "pl_radeerr2,",
  "pl_radelim,",
  "pl_radj,",
  "pl_bmasse,",
  "pl_bmasseerr1,",
  "pl_bmasseerr2,",
  "pl_bmasselim,",
  "pl_bmassj,",
  "pl_bmassprov,",
  "pl_dens,",
  "pl_orbeccen",
  "FROM pscomppars",
  "ORDER BY pl_name"
)

cat("\n========================================\n")
cat("CONSULTANDO NASA EXOPLANET ARCHIVE\n")
cat("========================================\n")

respuesta <- request(url_nasa) |>
  req_url_query(
    query = consulta,
    format = "csv"
  ) |>
  req_perform()

resp_check_status(respuesta)

contenido_csv <- resp_body_string(respuesta)

if (nchar(contenido_csv) == 0) {
  stop("ERROR: NASA devolvio una respuesta vacia.")
}


# 4. IMPORTACION DE LOS DATOS ---------------------------------

exoplanetas_original <- read_csv(
  I(contenido_csv),
  na = c("", "NA", "NaN", "null"),
  show_col_types = FALSE
)

columnas_esperadas <- c(
  "pl_name",
  "hostname",
  "pl_orbper",
  "pl_orbsmax",
  "pl_rade",
  "pl_radeerr1",
  "pl_radeerr2",
  "pl_radelim",
  "pl_radj",
  "pl_bmasse",
  "pl_bmasseerr1",
  "pl_bmasseerr2",
  "pl_bmasselim",
  "pl_bmassj",
  "pl_bmassprov",
  "pl_dens",
  "pl_orbeccen"
)

columnas_faltantes <- setdiff(
  columnas_esperadas,
  names(exoplanetas_original)
)

if (length(columnas_faltantes) > 0) {
  stop(
    paste(
      "ERROR: NASA no devolvio las columnas:",
      paste(columnas_faltantes, collapse = ", ")
    )
  )
}

cat("\nIMPORTACION COMPLETADA CORRECTAMENTE\n")


# 5. INFORMACION GENERAL --------------------------------------

cat("\n========================================\n")
cat("INFORMACION GENERAL\n")
cat("========================================\n")

cat("Fuente: NASA Exoplanet Archive\n")
cat("Tabla: PSCompPars\n")
cat("Registros:", nrow(exoplanetas_original), "\n")
cat("Variables:", ncol(exoplanetas_original), "\n")


# 6. REVISION DE INCERTIDUMBRES --------------------------------

variables_incertidumbre <- c(
  "pl_bmasseerr1",
  "pl_bmasseerr2",
  "pl_radeerr1",
  "pl_radeerr2"
)

cat("\nVALORES FALTANTES EN INCERTIDUMBRES\n")

for (variable in variables_incertidumbre) {
  cat(
    variable, ":",
    sum(is.na(exoplanetas_original[[variable]])),
    "\n"
  )
}

cat("\nPRIMERAS 10 OBSERVACIONES\n")
print(head(exoplanetas_original, 10))

cat("\nRESUMEN ESTADISTICO\n")
print(summary(exoplanetas_original))


# 7. GUARDAR COPIA DE LOS DATOS -------------------------------

archivo_salida <- file.path(
  directorio_resultados,
  "exoplanetas_original.csv"
)

write_csv(
  exoplanetas_original,
  archivo_salida
)

cat("\n========================================\n")
cat("PROCESO FINALIZADO CORRECTAMENTE\n")
cat("Registros descargados:", nrow(exoplanetas_original), "\n")
cat("Variables descargadas:", ncol(exoplanetas_original), "\n")
cat("Archivo guardado en:", archivo_salida, "\n")
cat("========================================\n")
