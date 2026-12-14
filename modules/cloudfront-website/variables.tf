variable "bucket_name" {
  description = "S3 bucket name for the website content. Must be globally unique."
  type        = string
}

variable "kms_key_arn" {
  description = "Optional customer-managed KMS key ARN for website bucket encryption. Null uses the AWS-managed S3 KMS key with no fixed monthly CMK cost."
  type        = string
  default     = null
}

variable "s3_access_logs_bucket_name" {
  description = "Central S3 bucket name that receives access logs for the website bucket."
  type        = string

  validation {
    condition     = trimspace(var.s3_access_logs_bucket_name) != ""
    error_message = "s3_access_logs_bucket_name must be a non-empty bucket name."
  }
}

variable "s3_access_logs_prefix" {
  description = "Prefix for website bucket access logs in the central logging bucket. Empty uses a module default."
  type        = string
  default     = ""
}

variable "cloudfront_access_logs_bucket_domain_name" {
  description = "S3 bucket domain name that receives CloudFront standard logs, for example logs-bucket.s3.amazonaws.com."
  type        = string

  validation {
    condition     = trimspace(var.cloudfront_access_logs_bucket_domain_name) != ""
    error_message = "cloudfront_access_logs_bucket_domain_name must be a non-empty S3 bucket domain name."
  }
}

variable "cloudfront_access_logs_prefix" {
  description = "Prefix for CloudFront access logs in the logging bucket. Empty uses a module default."
  type        = string
  default     = ""
}

variable "waf_web_acl_id" {
  description = "Optional WAF Web ACL ID or ARN associated with the CloudFront distribution. Null disables WAF association."
  type        = string
  default     = null

  validation {
    condition     = var.waf_web_acl_id == null || try(trimspace(var.waf_web_acl_id), "") != ""
    error_message = "waf_web_acl_id must be null or a non-empty Web ACL identifier."
  }
}

variable "api_origin_custom_headers" {
  description = <<-EOT
    Headers CloudFront injects on every request forwarded to the API origin, as a
    name => value map.

    A Lambda Function URL with authorization_type = "NONE" is publicly invokable, so
    CloudFront alone is not an access control — anything that can reach the Function URL
    bypasses the distribution entirely. Injecting a shared secret here lets the origin
    verify a request actually came through CloudFront and reject the rest.

    Defaults to empty, which emits no custom_header block at all, so existing consumers
    are unaffected.
  EOT
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "api_gateway_url" {
  description = "API Gateway HTTP invoke URL (e.g. https://abc.execute-api.us-east-1.amazonaws.com). Required when api_path_patterns is non-empty."
  type        = string
  default     = null

  validation {
    condition     = length(var.api_path_patterns) == 0 || var.api_gateway_url != null
    error_message = "api_gateway_url must be provided when api_path_patterns is non-empty."
  }
}

variable "api_path_patterns" {
  description = "CloudFront path patterns to route to the API Gateway origin instead of S3. e.g. [\"/contact\", \"/flemming-inscricao\"]."
  type        = list(string)
  default     = []
}

variable "domain_names" {
  description = "Custom domain names (aliases) for the CloudFront distribution. Leave empty to use the CloudFront default domain, which AWS restricts to the legacy TLSv1 viewer policy."
  type        = list(string)
  default     = []
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for the custom domain names. Must be in us-east-1. Required when domain_names is non-empty."
  type        = string
  default     = null

  validation {
    condition     = length(var.domain_names) == 0 || try(trimspace(var.acm_certificate_arn), "") != ""
    error_message = "acm_certificate_arn must be provided and non-empty when domain_names is non-empty."
  }
}

variable "price_class" {
  description = "CloudFront price class. PriceClass_100 = NA+EU only (cheapest). PriceClass_200 = +Asia/ME/Africa. PriceClass_All = all edge locations."
  type        = string
  default     = "PriceClass_100"

  validation {
    condition     = contains(["PriceClass_100", "PriceClass_200", "PriceClass_All"], var.price_class)
    error_message = "Must be PriceClass_100, PriceClass_200, or PriceClass_All."
  }
}

variable "default_root_object" {
  description = "Object to return when the root URL is requested."
  type        = string
  default     = "index.html"
}

variable "not_found_page" {
  description = "Path to the 404 error page (must exist in the S3 bucket)."
  type        = string
  default     = "/404.html"
}

variable "error_page" {
  description = "Path to the 500 error page (must exist in the S3 bucket)."
  type        = string
  default     = "/500.html"
}

variable "error_caching_min_ttl" {
  description = "Minimum TTL in seconds for caching error responses. Set to 0 during debugging to see errors immediately. Higher values (e.g., 300) reduce origin load in production."
  type        = number
  default     = 10

  validation {
    condition     = var.error_caching_min_ttl >= 0 && var.error_caching_min_ttl <= 31536000
    error_message = "error_caching_min_ttl must be between 0 and 31536000 (1 year)."
  }
}

variable "cloudfront_function_arn" {
  description = "ARN of a CloudFront Function to attach to the default cache behaviour as a viewer-response event. Set to null to skip."
  type        = string
  default     = null
  validation {
    condition     = var.cloudfront_function_arn == null || try(trimspace(var.cloudfront_function_arn), "") != ""
    error_message = "cloudfront_function_arn must be null or a non-empty CloudFront Function ARN."
  }
}

variable "viewer_request_function_arn" {
  description = "ARN of a CloudFront Function to attach to the default cache behaviour as a viewer-request event (runs before the request reaches the origin). Use for URL rewriting. Set to null to skip."
  type        = string
  default     = null
  validation {
    condition     = var.viewer_request_function_arn == null || try(trimspace(var.viewer_request_function_arn), "") != ""
    error_message = "viewer_request_function_arn must be null or a non-empty CloudFront Function ARN."
  }
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}

variable "prevent_destroy" {
  description = "Set true in production to block accidental resource destruction. Uses a terraform_data guard — to destroy the module, set this to false and apply first."
  type        = bool
  default     = false
}

variable "cache_policy_id" {
  description = "CloudFront managed cache policy ID for the default cache behaviour. Use CachingOptimized (658327ea) in prod and CachingDisabled (4135ea2d) in dev to avoid invalidation costs and ensure fresh responses during development."
  type        = string
  default     = "658327ea-f89d-4fab-a63d-7e88639e58f6" # CachingOptimized

  validation {
    condition     = trimspace(var.cache_policy_id) != ""
    error_message = "cache_policy_id must be a non-empty managed policy UUID."
  }
}

variable "private_download" {
  description = <<-EOT
    Enables a second, SIGNED-URL-ONLY cache behavior fronting an externally
    managed private S3 bucket (one this module does NOT create or own --
    the caller's own bucket, e.g. a `modules/s3-bucket` instance elsewhere in
    their stack). null (the default) adds no extra origin, no extra
    behavior, no key group -- this module behaves exactly as before.

    Use this for a "gated document download" flow: the caller's own Lambda
    generates a CloudFront SIGNED URL (not an S3 presigned URL) pointed at
    this behavior's path pattern, so end users never see a raw
    *.s3.amazonaws.com link -- the URL stays on this distribution's own
    custom domain throughout.
  EOT
  type = object({
    bucket_arn                  = string
    bucket_regional_domain_name = string
    path_pattern                = string
    public_key_pem              = string
  })
  default = null

  # try(..., true) rather than var.private_download == null || <expr>: `||`
  # is not reliably short-circuiting across all Terraform versions (see the
  # same note in modules/budget/variables.tf), so the guard has to be
  # structural — a failed dereference on a null object means "not
  # applicable", not "violated".
  validation {
    condition = try(
      trimspace(var.private_download.bucket_arn) != "" &&
      trimspace(var.private_download.bucket_regional_domain_name) != "" &&
      trimspace(var.private_download.path_pattern) != "" &&
      trimspace(var.private_download.public_key_pem) != "",
      true,
    )
    error_message = "private_download.bucket_arn, bucket_regional_domain_name, path_pattern, and public_key_pem must all be non-empty when private_download is set."
  }
}
