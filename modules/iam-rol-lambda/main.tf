## Igual patrón, confianza lambda.amazonaws.com + permisos S3/Logs/EventBridge/lo que necesite.
data "aws_iam_policy_document" "confianza_lambda" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { 
        type = "Service" 
    identifiers = ["lambda.amazonaws.com"] 
    }
  }
}

resource "aws_iam_role" "this" {
  name               = var.nombre_rol
  assume_role_policy = data.aws_iam_policy_document.confianza_lambda.json
  tags               = var.etiquetas
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# accesos S3/Logs/EventBridge según el caso - RECORDATORIO: PREGUNTAR
resource "aws_iam_role_policy_attachment" "s3_acceso" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}
resource "aws_iam_role_policy_attachment" "eventbridge_full_access" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEventBridgeFullAccess"
}
resource "aws_iam_role_policy_attachment" "cloudwatch_full_access" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
}
resource "aws_iam_role_policy" "inline" {
  for_each = { for i, p in var.politicas_inline_json : i => p }
  role     = aws_iam_role.this.id
  policy   = each.value
}