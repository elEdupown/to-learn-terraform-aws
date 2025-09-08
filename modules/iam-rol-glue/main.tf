data "aws_iam_policy_document" "confianza_glue" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { 
        type = "Service" 
    identifiers = ["glue.amazonaws.com"] 
    }
  }
}

resource "aws_iam_role" "this" {
  name               = var.nombre_rol
  assume_role_policy = data.aws_iam_policy_document.confianza_glue.json
  tags               = var.etiquetas
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

# accesos S3/Athena/Logs según el caso - RECORDATORIO: PREGUNTAR
resource "aws_iam_role_policy_attachment" "s3_acceso" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

resource "aws_iam_role_policy_attachment" "athena_basico" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonAthenaFullAccess"
}

resource "aws_iam_role_policy" "inline" {
  for_each = { for i, p in var.politicas_inline_json : i => p }
  role     = aws_iam_role.this.id
  policy   = each.value
}

data "aws_iam_policy_document" "acceso_minimo" {
  statement {
    sid     = "S3ListBucket"
    actions = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.nombre_bucket}"]
  }
  statement {
    sid     = "S3ObjetosPrefijos"
    actions = ["s3:GetObject","s3:PutObject","s3:DeleteObject"]
    resources = [
      for p in var.prefijos_s3 :
      "arn:aws:s3:::${var.nombre_bucket}/${p}*"
    ]
  }
  statement {
    sid       = "KMSUsoBasico"
    actions   = ["kms:Encrypt","kms:Decrypt","kms:GenerateDataKey","kms:DescribeKey"]
    resources = [var.kms_arn]
  }
  dynamic "statement" {
    for_each = length(var.arns_secrets) == 0 ? [] : [1]
    content {
      sid       = "SecretsGet"
      actions   = ["secretsmanager:GetSecretValue"]
      resources = var.arns_secrets
    }
  }
}

resource "aws_iam_role_policy" "minimo" {
  name   = "acceso-minimo-s3-kms-secrets"
  role   = aws_iam_role.este.id
  policy = data.aws_iam_policy_document.acceso_minimo.json
}

