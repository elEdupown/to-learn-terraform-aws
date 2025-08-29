locals {
  # prefijo consistente: <proyecto>-<entorno>
  prefijo_nombre = "${var.nombre_proyecto}-${terraform.workspace}"
  etiquetas      = merge(var.etiquetas_comunes, { Proyecto = var.nombre_proyecto, Entorno = terraform.workspace })
}