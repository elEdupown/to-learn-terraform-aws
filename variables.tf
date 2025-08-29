variable "s3_bucket_names" {
  description = "Lista de nombres de buckets S3 a los que Glue podrá leer y escribir"
  type        = list(string)
}

variable "region" {
  description = "Región AWS usada para construir ARNs de CloudWatch Logs"
  type        = string
  default     = "us-east-1"
}