provider "aws" {
  region = "us-west-2"
}
## IAM Role for Glue ##
resource "aws_iam_role" "glue_role" {
  name = "glue_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      },
    ]
  })
}


## Up a Glue Job ##
resource "aws_glue_job" "example" {
  name     = "example"
  role_arn = aws_iam_role.glue_role.arn

  command {
    name            = "glueetl"
    script_location = "s3://path/to/your/script.py"
  }
}
