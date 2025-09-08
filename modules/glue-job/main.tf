resource "aws_s3_object" "script" {
  bucket = var.bucket_scripts
  key    = var.clave_s3_script
  source = var.ruta_local_script
  etag   = filemd5(var.ruta_local_script)
}

resource "aws_glue_job" "this" {
  name                = var.nombre_job
  role_arn            = var.arn_rol
  glue_version        = var.version_glue
  worker_type         = var.tipo_worker
  number_of_workers   = var.numero_workers
  default_arguments   = var.argumentos_predeterminados
  tags                = var.etiquetas

  command {
    name            = "glueetl"
    script_location = "s3://${var.bucket_scripts}/${aws_s3_object.script.key}"
    python_version  = "3"
  }
}
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/glue_job