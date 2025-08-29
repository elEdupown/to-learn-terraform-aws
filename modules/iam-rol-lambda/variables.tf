variable "nombre_rol" {
  description = "Nombre del rol IAM"
  type        = string
}

variable "etiquetas" {
  description = "Etiquetas para el rol IAM"
  type        = map(string)
  default     = { GestionadoPor = "terraform" }
}

variable "politicas_inline_json" {
  description = "Políticas en línea para el rol IAM"
  type        = list(string)
  default     = []
}
