variable "nombre_bucket" {
    type = string
}

variable "etiquetas" {
    type = map(string)
    default = {}   
}