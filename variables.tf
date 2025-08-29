variable "region_aws" {
  description = "Región AWS"
  type        = string
}
variable "nombre_proyecto" {
  description = "Nombre lógico del proyecto"
  type        = string
}
variable "etiquetas_comunes" {
  description = "Etiquetas base para todos los recursos"
  type        = map(string)
  default     = { GestionadoPor = "terraform" }
}
