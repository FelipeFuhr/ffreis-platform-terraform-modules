output "distribution_id" {
  description = "CloudFront distribution ID."
  value       = aws_cloudfront_distribution.website.id
}

output "distribution_domain_name" {
  description = "CloudFront distribution domain name (*.cloudfront.net). Use as the alias target for Route 53 records."
  value       = aws_cloudfront_distribution.website.domain_name
}

output "distribution_hosted_zone_id" {
  description = "Route 53 hosted zone ID for the CloudFront distribution. Use with alias records."
  value       = aws_cloudfront_distribution.website.hosted_zone_id
}

output "distribution_arn" {
  description = "CloudFront distribution ARN."
  value       = aws_cloudfront_distribution.website.arn
}

output "bucket_id" {
  description = "S3 bucket name (ID)."
  value       = aws_s3_bucket.website.id
}

output "bucket_arn" {
  description = "S3 bucket ARN."
  value       = aws_s3_bucket.website.arn
}

output "bucket_regional_domain_name" {
  description = "S3 bucket regional domain name."
  value       = aws_s3_bucket.website.bucket_regional_domain_name
}

output "cloudfront_url" {
  description = "Direct HTTPS URL to the CloudFront distribution. Use this to verify the distribution works before DNS propagation."
  value       = "https://${aws_cloudfront_distribution.website.domain_name}/"
}

output "encryption_algorithm" {
  description = "S3 bucket encryption algorithm in use (AES256 = SSE-S3, aws:kms = SSE-KMS)."
  value       = one(aws_s3_bucket_server_side_encryption_configuration.website.rule[*].apply_server_side_encryption_by_default[0].sse_algorithm)
}

output "private_download_key_pair_id" {
  description = "CloudFront public key ID for the private_download trusted key group. The caller's Lambda passes this as Key-Pair-Id when generating a CloudFront signed URL. null when private_download is not set."
  value       = var.private_download != null ? aws_cloudfront_public_key.private_download[0].id : null
}

output "private_download_bucket_policy_statement_json" {
  description = <<-EOT
    JSON-encoded IAM policy STATEMENT (not a full document) granting
    cloudfront.amazonaws.com s3:GetObject on the caller's private download
    bucket, scoped to this distribution via an AWS:SourceArn condition on
    distribution_arn. This module does not own that bucket and so cannot
    attach a bucket policy to it directly -- the caller merges this
    statement into their own bucket policy document instead. null when
    private_download is not set.
  EOT
  value = var.private_download != null ? jsonencode({
    Sid       = "AllowCloudFrontPrivateDownloadOAC"
    Effect    = "Allow"
    Principal = { Service = "cloudfront.amazonaws.com" }
    Action    = "s3:GetObject"
    Resource  = "${var.private_download.bucket_arn}/*"
    Condition = {
      StringEquals = {
        "AWS:SourceArn" = aws_cloudfront_distribution.website.arn
      }
    }
  }) : null
}
