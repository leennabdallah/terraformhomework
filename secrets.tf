resource "aws_ssm_parameter" "db_password" {
  name  = "/lab/database/password"
  type  = "SecureString"
  value = "SuperSecret123!"

  tags = {
    Name = "db-password"
  }
}

resource "aws_ssm_parameter" "app_config" {
  name  = "/lab/app/config"
  type  = "String"
  value = "production"

  tags = {
    Name = "app-config"
  }
}

resource "aws_iam_role" "ec2_ssm_role" {
  name = "lab-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "ssm_read_policy" {
  name = "lab-ssm-read-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ]
        Resource = [
          aws_ssm_parameter.db_password.arn,
          aws_ssm_parameter.app_config.arn
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_ssm_read" {
  role       = aws_iam_role.ec2_ssm_role.name
  policy_arn = aws_iam_policy.ssm_read_policy.arn
}

resource "aws_iam_instance_profile" "ec2_ssm_profile" {
  name = "lab-ec2-ssm-profile"
  role = aws_iam_role.ec2_ssm_role.name
}