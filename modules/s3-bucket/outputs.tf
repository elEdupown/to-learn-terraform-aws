output "nombre" { value = aws_s3_bucket.principal.bucket }
output "arn"    { value = aws_s3_bucket.principal.arn }
output "region" { value = aws_s3_bucket.principal.region }