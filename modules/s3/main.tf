# S3 BUCKET CONFIGURATION

resource "aws_s3_bucket" "application" {
  bucket = var.bucket_name
  tags   = var.tags
}


# S3 VERSIONING CONFIGURATION

resource "aws_s3_bucket_versioning" "application" {
  bucket = aws_s3_bucket.application.id

  versioning_configuration {
    status = "Enabled"
  }
}


# S3 ENCRYPTION CONFIGURATION

resource "aws_s3_bucket_server_side_encryption_configuration" "application" {
  bucket = aws_s3_bucket.application.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


# S3 PUBLIC ACCESS BLOCK CONFIGURATION

resource "aws_s3_bucket_public_access_block" "application" {
  bucket = aws_s3_bucket.application.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# S3 TRANSPORT SECURITY POLICY

data "aws_iam_policy_document" "bucket_security" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.application.arn,
      "${aws_s3_bucket.application.arn}/*"
    ]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}


# S3 BUCKET POLICY

resource "aws_s3_bucket_policy" "application" {
  bucket = aws_s3_bucket.application.id
  policy = data.aws_iam_policy_document.bucket_security.json

  depends_on = [aws_s3_bucket_public_access_block.application]
}


# S3 LIFECYCLE CONFIGURATION

resource "aws_s3_bucket_lifecycle_configuration" "application" {
  bucket = aws_s3_bucket.application.id

  rule {
    id     = "expire-noncurrent-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }
  }

  depends_on = [aws_s3_bucket_versioning.application]
}


# S3 READ-ONLY IAM POLICY DOCUMENT

data "aws_iam_policy_document" "s3_read_only" {
  count = var.enable_iam ? 1 : 0

  statement {
    sid       = "ListBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.application.arn]
  }

  statement {
    sid       = "ReadObjects"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.application.arn}/*"]
  }
}


# S3 READ-ONLY IAM POLICY

resource "aws_iam_policy" "s3_read_only" {
  count = var.enable_iam ? 1 : 0

  name        = "${var.bucket_name}-read-only"
  description = "Read-only access to ${var.bucket_name}"
  policy      = data.aws_iam_policy_document.s3_read_only[0].json

  tags = var.tags
}