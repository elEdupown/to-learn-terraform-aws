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
