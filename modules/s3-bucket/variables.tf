variable "nombre_bucket" {
    type = string
}

variable "etiquetas" {
    type = map(string)
    default = {}   
}

variable "kms_arn" {
  description = "ARN de la CMK para cifrado SSE-KMS"
  type        = string
  default     = null
}
