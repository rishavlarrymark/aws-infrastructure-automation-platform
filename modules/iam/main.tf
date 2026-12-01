# IAM TRUST POLICY DOCUMENT

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = [var.service_principal]
    }

    actions = ["sts:AssumeRole"]
  }
}


# IAM ROLE

resource "aws_iam_role" "application" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}


# IAM PERMISSIONS POLICY DOCUMENT

data "aws_iam_policy_document" "permissions" {
  statement {
    effect    = "Allow"
    actions   = var.policy_actions
    resources = var.policy_resources
  }
}


# IAM PERMISSIONS POLICY

resource "aws_iam_policy" "permissions" {
  name        = "${var.role_name}-policy"
  description = "Permissions for ${var.role_name}"
  policy      = data.aws_iam_policy_document.permissions.json
  tags        = var.tags
}


# IAM ROLE POLICY ATTACHMENT

resource "aws_iam_role_policy_attachment" "permissions" {
  role       = aws_iam_role.application.name
  policy_arn = aws_iam_policy.permissions.arn
}


# IAM INSTANCE PROFILE

resource "aws_iam_instance_profile" "application" {
  name = var.role_name
  role = aws_iam_role.application.name
  tags = var.tags
}


# S3 PERMISSIONS POLICY DOCUMENT

data "aws_iam_policy_document" "application_s3" {
  statement {
    sid       = "ListApplicationBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [var.s3_bucket_arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["task-uploads", "task-uploads/*"]
    }
  }

  statement {
    sid    = "ManageApplicationObjects"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]

    resources = [
      "${var.s3_bucket_arn}/task-uploads/*"
    ]
  }
}


# S3 IAM POLICY

resource "aws_iam_policy" "application_s3" {
  name        = "${var.role_name}-s3-access"
  description = "S3 access restricted to task-uploads prefix"

  policy = data.aws_iam_policy_document.application_s3.json
  tags   = var.tags
}


# S3 IAM ROLE POLICY ATTACHMENT

resource "aws_iam_role_policy_attachment" "application_s3" {
  role       = aws_iam_role.application.name
  policy_arn = aws_iam_policy.application_s3.arn
}