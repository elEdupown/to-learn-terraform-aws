# 1) Clave KMS
module "kms" {
  source       = "../../modules/kms-clave"
  nombre_alias = "${local.prefijo_nombre}-cmk"
  etiquetas    = local.etiquetas
}

# 2) Bucket operativo
module "bucket_operaciones" {
  source         = "../../modules/s3-bucket"
  nombre_bucket  = "${local.prefijo_nombre}-operaciones"
  kms_arn        = module.kms.arn
  etiquetas      = local.etiquetas
}

# prefijos lógicos
resource "aws_s3_object" "carpetas" {
  for_each = toset(["upload/","upload/encrypted/","from_nifi/","to_gcp/","tmp/"])
  bucket   = module.bucket_operaciones.nombre
  key      = each.value
  content  = ""
}

# 3) Secrets (PGP pública y credenciales SFTP si aplica)
module "secreto_pgp" {
  source         = "../../modules/secrets-manager"
  nombre_secreto = "${local.prefijo_nombre}-pgp-publica"
  kms_arn        = module.kms.arn
  valor_json     = jsonencode({ public_key_armored = file("${path.root}/../../assets/llave_pgp_publica.asc") })
  etiquetas      = local.etiquetas
}

# 4) Roles (Glue y Lambda) con política mínima S3/KMS/Secrets (ver ajuste arriba)
module "rol_glue" {
  source     = "../../modules/iam-rol-glue"
  nombre_rol = "${local.prefijo_nombre}-rol-glue"
  # pasa ARNs/vars para componer la política inline en ese módulo
  etiquetas  = local.etiquetas
}

module "rol_lambda" {
  source     = "../../modules/iam-rol-lambda"
  nombre_rol = "${local.prefijo_nombre}-rol-lambda"
  etiquetas  = local.etiquetas
}

# 5) Glue ETL principal
module "glue_job_campanias" {
  source                    = "../../modules/glue-job"
  nombre_job                = "${local.prefijo_nombre}-etl-campanias"
  arn_rol                   = module.rol_glue.arn_rol
  bucket_scripts            = module.bucket_operaciones.nombre
  ruta_local_script         = "${path.root}/../../scripts/glue/etl_campanias.py"
  clave_s3_script           = "glue/etl_campanias.py"
  argumentos_predeterminados = {
    "--TempDir"               = "s3://${module.bucket_operaciones.nombre}/tmp/"
    "--kms-key-arn"           = module.kms.arn
  }
  etiquetas = local.etiquetas
}

# 6) Glue que envía CSV/XML al SFTP (elige cifrado por arg)
module "glue_job_envio_sftp" {
  source                    = "../../modules/glue-job"
  nombre_job                = "${local.prefijo_nombre}-envio-sftp"
  arn_rol                   = module.rol_glue.arn_rol
  bucket_scripts            = module.bucket_operaciones.nombre
  ruta_local_script         = "${path.root}/../../scripts/glue/enviar_csv_xml_a_sftp.py"
  clave_s3_script           = "glue/enviar_csv_xml_a_sftp.py"
  argumentos_predeterminados = {
    "--tipo_encriptacion"     = "PGP"             # o "AES256"
    "--pgp-public-key-secret-arn" = module.secreto_pgp.arn
    "--kms-key-arn"           = module.kms.arn
    "--ruta_entrada"          = "s3://${module.bucket_operaciones.nombre}/upload/"
    "--ruta_salida"           = "s3://${module.bucket_operaciones.nombre}/to_gcp/"
  }
  etiquetas = local.etiquetas
}

# 7) Transfer Family (SFTP) para integrarse con GCP/NiFi
module "sftp" {
  source         = "../../modules/transfer-sftp-s3"
  nombre_servidor= "${local.prefijo_nombre}-sftp"
  bucket_backend = module.bucket_operaciones.nombre
  ruta_home      = "to_gcp/"
  kms_arn        = module.kms.arn
  usuarios = [{
    nombre              = "nifi_gcp"
    tipo_autenticacion  = "SSH_KEY"
    llave_ssh           = "ssh-rsa AAAA.... nifi@gcp"   # o pasa por Secrets si prefieres
    rol_iam_arn         = module.rol_lambda.arn_rol     # crea uno específico SFTP-User si quieres
  }]
  etiquetas = local.etiquetas
}

# 8) Lambdas + cron (check_descifrado, importar_api, check_importacion)
# (igual que te mostré antes; reusa módulo lambda-funcion + eventbridge-regla)
