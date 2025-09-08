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

variable "nombre_bucket" { 
  type = string 
}
variable "kms_arn"       { 
  type = string 
}
variable "prefijos_s3"   { 
  type = list(string) 
} # p.ej. ["upload/","upload/encrypted/","from_nifi/","to_gcp/","tmp/"]
variable "arns_secrets"  { 
  type = list(string) 
  default = [] 
}

variable "prefijo-nombre" {
  type = string
}