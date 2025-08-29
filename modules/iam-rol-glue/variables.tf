variable "nombre_rol" { 
    type = string 
}
variable "politicas_inline_json" {
  description = "Lista de políticas inline en JSON (opcional)"
  type        = list(string)
  default     = []
}
variable "etiquetas" { 
    type = map(string) 
    default = {} 
}
