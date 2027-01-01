data "aws_iam_policy_document" "this" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["bedrock.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:bedrock:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:knowledge-base/*"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "ShopSmartKnowledgeBaseRole"
  assume_role_policy = data.aws_iam_policy_document.this.json
}

data "aws_iam_policy_document" "this" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::shopsmart-knowledge-base-${data.aws_caller_identity.current.account_id}"]
  }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::shopsmart-knowledge-base-${data.aws_caller_identity.current.account_id}/*"]
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "ShopSmartKnowledgeBaseS3Read"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.this.json
}