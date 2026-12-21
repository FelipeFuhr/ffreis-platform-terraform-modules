data "aws_caller_identity" "current" {}

# ---------------------------------------------------------------------------
# Read-only tier: Describe/Get/List metadata (cannot be scoped to a resource
# or a tag -- AWS does not support resource-level permissions for most
# Describe/List actions) plus read access to the shared Terraform state
# backend. Action list mirrors ffreis-flemming-infra's terraform_plan_readonly
# policy, which arrived at this list from its own state inventory -- kept
# here as the one shared copy instead of a hand-rolled list per repo.
# ---------------------------------------------------------------------------
#tfsec:ignore:aws-iam-no-policy-wildcards
data "aws_iam_policy_document" "readonly" {
  #checkov:skip=CKV_AWS_356:Describe/Get/List actions require Resource "*"; AWS has no resource-level permissions for most of them.

  statement {
    sid    = "ReadOnlyMetadata"
    effect = "Allow"
    actions = [
      "acm:Describe*", "acm:Get*", "acm:List*",
      "apigateway:GET",
      "bedrock:Get*", "bedrock:List*",
      "budgets:Describe*", "budgets:ListTagsForResource", "budgets:ViewBudget",
      "cloudfront:Get*", "cloudfront:List*",
      "cloudtrail:Describe*", "cloudtrail:Get*", "cloudtrail:List*",
      "cloudwatch:Describe*", "cloudwatch:Get*", "cloudwatch:List*",
      "dynamodb:Describe*", "dynamodb:List*",
      "ec2:Describe*",
      "events:Describe*", "events:List*",
      "firehose:Describe*", "firehose:List*",
      "iam:Get*", "iam:List*",
      "kms:Describe*", "kms:Get*", "kms:List*",
      "lambda:Get*", "lambda:List*",
      "logs:Describe*", "logs:Get*", "logs:List*",
      "rds:Describe*",
      "route53:Get*", "route53:List*",
      "s3:GetAccelerateConfiguration", "s3:GetBucketAcl", "s3:GetBucketCORS",
      "s3:GetBucketLocation", "s3:GetBucketLogging", "s3:GetBucketNotification",
      "s3:GetBucketObjectLockConfiguration", "s3:GetBucketOwnershipControls",
      "s3:GetBucketPolicy", "s3:GetBucketPublicAccessBlock", "s3:GetBucketRequestPayment",
      "s3:GetBucketTagging", "s3:GetBucketVersioning", "s3:GetBucketWebsite",
      "s3:GetEncryptionConfiguration", "s3:GetLifecycleConfiguration",
      "s3:GetReplicationConfiguration", "s3:ListAllMyBuckets", "s3:ListBucket",
      "ses:Describe*", "ses:Get*", "ses:List*",
      "sesv2:Get*", "sesv2:List*",
      "sns:Get*", "sns:List*",
      "sqs:Get*", "sqs:List*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "ReadTerraformState"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:ListBucket",
    ]
    resources = [
      "arn:aws:s3:::*tf-state*",
      "arn:aws:s3:::*tf-state*/*",
      "arn:aws:s3:::*terraform-state*",
      "arn:aws:s3:::*terraform-state*/*",
    ]
  }

  statement {
    sid    = "ReadDynamoDBLocks"
    effect = "Allow"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:DescribeTable",
      "dynamodb:Query",
    ]
    resources = ["arn:aws:dynamodb:*:${data.aws_caller_identity.current.account_id}:table/*lock*"]
  }
}

# ---------------------------------------------------------------------------
# Project-write tier: everything in "readonly", plus write access scoped to
# this project's own resources. Two scoping mechanisms, because no single one
# covers every service:
#   - ARN-prefix, for resources named "${var.project}-*" by the fleet's own
#     naming convention.
#   - aws:ResourceTag/Project (mutate) and aws:RequestTag/Project (create),
#     for write APIs that support resource-tag conditions, backed by the
#     "Project" tag the shared tagging module stamps on every resource.
# Genuinely destructive, unscopable actions (s3:DeleteBucket,
# dynamodb:DeleteTable, iam:DeleteRole, ...) are NOT denied here -- that is
# the fleet-wide permissions boundary's job, enforced once there instead of
# copy-pasted into every project's policy.
# ---------------------------------------------------------------------------
#tfsec:ignore:aws-iam-no-policy-wildcards
data "aws_iam_policy_document" "project_write" {
  #checkov:skip=CKV_AWS_356:Terraform apply requires broad write access; destructive actions are blocked by the fleet-wide permissions boundary, not duplicated here.

  source_policy_documents = [data.aws_iam_policy_document.readonly.json]

  statement {
    sid     = "ManageTerraformState"
    effect  = "Allow"
    actions = ["s3:*"]
    resources = [
      "arn:aws:s3:::*tf-state*",
      "arn:aws:s3:::*tf-state*/*",
      "arn:aws:s3:::*terraform-state*",
      "arn:aws:s3:::*terraform-state*/*",
    ]
  }

  statement {
    sid    = "ManageDynamoDBLocks"
    effect = "Allow"
    actions = [
      "dynamodb:PutItem",
      "dynamodb:GetItem",
      "dynamodb:DeleteItem",
      "dynamodb:UpdateItem",
      "dynamodb:DescribeTable",
    ]
    resources = ["arn:aws:dynamodb:*:${data.aws_caller_identity.current.account_id}:table/*lock*"]
  }

  statement {
    sid    = "WriteOwnNamedS3"
    effect = "Allow"
    actions = [
      "s3:CreateBucket", "s3:PutBucketPolicy", "s3:PutBucketTagging",
      "s3:PutEncryptionConfiguration", "s3:PutLifecycleConfiguration",
      "s3:PutBucketVersioning", "s3:PutBucketCORS", "s3:PutBucketWebsite",
      "s3:PutBucketPublicAccessBlock", "s3:PutBucketNotification",
      "s3:PutBucketLogging", "s3:PutBucketObjectLockConfiguration",
      "s3:PutAccelerateConfiguration", "s3:PutReplicationConfiguration",
    ]
    resources = ["arn:aws:s3:::${var.project}-*"]
  }

  statement {
    sid    = "WriteOwnNamedS3Objects"
    effect = "Allow"
    actions = [
      "s3:PutObject", "s3:GetObject", "s3:DeleteObject",
      "s3:PutObjectTagging", "s3:PutObjectAcl",
    ]
    resources = ["arn:aws:s3:::${var.project}-*/*"]
  }

  statement {
    sid     = "WriteOwnNamedDynamoDB"
    effect  = "Allow"
    actions = ["dynamodb:*"]
    resources = [
      "arn:aws:dynamodb:*:${data.aws_caller_identity.current.account_id}:table/${var.project}-*",
      "arn:aws:dynamodb:*:${data.aws_caller_identity.current.account_id}:table/${var.project}-*/index/*",
    ]
  }

  statement {
    sid     = "WriteOwnNamedLambda"
    effect  = "Allow"
    actions = ["lambda:*"]
    resources = [
      "arn:aws:lambda:*:${data.aws_caller_identity.current.account_id}:function:${var.project}-*",
    ]
  }

  statement {
    sid     = "WriteOwnNamedLogGroups"
    effect  = "Allow"
    actions = ["logs:*LogGroup*", "logs:PutRetentionPolicy", "logs:TagResource"]
    resources = [
      "arn:aws:logs:*:${data.aws_caller_identity.current.account_id}:log-group:*${var.project}*",
      "arn:aws:logs:*:${data.aws_caller_identity.current.account_id}:log-group:*${var.project}*:*",
    ]
  }

  statement {
    sid    = "WriteOwnTaggedResources"
    effect = "Allow"
    # Services whose mutate/delete APIs support the aws:ResourceTag condition
    # key. Does NOT cover every service -- CloudFront/ACM/Route53 actions
    # mostly require Resource "*" with no resource-level permissions at all.
    # That is an honest, documented gap (see README), not papered over here.
    actions   = ["ec2:*", "sns:*", "sqs:*"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Project"
      values   = [var.project]
    }
  }

  statement {
    sid    = "CreateOwnTaggedResources"
    effect = "Allow"
    # RequestTag, not ResourceTag -- the resource doesn't exist yet at
    # authorization time for a Create call.
    actions = [
      "dynamodb:CreateTable", "dynamodb:TagResource",
      "lambda:CreateFunction", "lambda:TagResource",
      "ec2:RunInstances", "ec2:CreateTags", "ec2:CreateSecurityGroup",
      "sns:CreateTopic", "sns:TagResource",
      "sqs:CreateQueue", "sqs:TagQueue",
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestTag/Project"
      values   = [var.project]
    }
  }
}
