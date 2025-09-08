resource "aws_s3_bucket" "principal" {
  bucket = var.nombre_bucket
  tags   = var.etiquetas
}

resource "aws_s3_bucket_public_access_block" "bloqueo" {
  bucket                  = aws_s3_bucket.principal.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "sse" {
  count  = var.kms_arn == null ? 0 : 1
  bucket = aws_s3_bucket.principal.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_arn
    }
  }
}

