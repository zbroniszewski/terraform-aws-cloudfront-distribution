terraform {
  # This module is now only being tested with Terraform 0.13.x. However, to make upgrading easier, we are setting
  # 0.12.26 as the minimum version, as that version added support for required_providers with source URLs, making it
  # forwards compatible with 0.13.x code.
  required_version = ">= 0.12.26"
}

module "utils" {
  source  = "cloudposse/utils/aws"
  version = "1.1.0"
}

resource "random_id" "default" {
  byte_length = 4
}

module "label_default" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  namespace   = var.namespace
  stage       = var.stage
  environment = module.utils.region_az_alt_code_maps.to_short["us-east-1"]
  label_order = ["namespace", "stage", "name", "attributes", "environment"]
  name        = "aws-cloudfront"
}

module "label_s3_bucket" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  attributes = [random_id.default.hex]

  context = module.label_default.context
}

module "label_cloudfront" {
  source     = "cloudposse/label/null"
  version    = "0.25.0"
  attributes = [random_id.default.hex]
  context    = module.label_default.context
}

module "s3_bucket" {
  source  = "cloudposse/s3-bucket/aws"
  version = "3.0.0"

  # Feature flags
  # versioning_enabled = false
  s3_object_ownership = "BucketOwnerEnforced"

  # Object access and permissions
  # source_policy_documents = try([each.value.bucket_policy], [])

  # Lifecycle configurations
  # force_destroy = try(each.value.force_destroy, false)

  context = module.label_s3_bucket.context
}

resource "aws_s3_object" "index" {
  bucket = module.s3_bucket.bucket_id
  key    = "index.html"
  source = "index.html"

  etag = filemd5("index.html")
}

module "cloudfront" {
  source              = "../.."
  default_root_object = "index.html"
  origins = {
    "example" = {
      name   = "example"
      domain = module.s3_bucket.bucket_regional_domain_name
      origin_access_control = {
        description      = "example"
        origin_type      = "s3"
        signing_behavior = "always"
        signing_protocol = "sigv4"
      }
    }
  }
  default_behavior = {
    origin_id                = "example"
    allowed_methods          = ["GET", "HEAD", "OPTIONS"]
    cached_methods           = ["GET", "HEAD"]
    viewer_protocol_policy   = "redirect-to-https"
    compress                 = true
    cache_policy_id          = null
    origin_request_policy_id = null
    cache_policy = {
      default_ttl                   = 86400
      min_ttl                       = 0
      max_ttl                       = 31536000
      enable_accept_encoding_brotli = true
      enable_accept_encoding_gzip   = true
      cookies_config = {
        cookie_behavior = "none"
        items           = []
      }
      headers_config = {
        header_behavior = "none"
        items           = []
      }
      query_strings_config = {
        query_string_behavior = "none"
        items                 = []
      }
    }
    lambda_function_associations = {
      "origin-request" = {
        description = "Handle URI rewrites."
        source_path = "${path.module}/functions/origin-request"
        runtime     = "nodejs18.x"
        handler     = "index.handler"
      }
    }
  }
  context = module.label_cloudfront.context
}

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "s3_bucket" {
  statement {
    sid = "AllowCloudFrontServicePrincipalReadOnly"
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    effect  = "Allow"
    actions = ["s3:GetObject"]
    resources = [
      "arn:aws:s3:::${module.s3_bucket.bucket_id}/*"
    ]
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceARN"
      values   = ["arn:aws:cloudfront::${data.aws_caller_identity.current.account_id}:distribution/${module.cloudfront.distribution_id}"]
    }
  }
}

resource "aws_s3_bucket_policy" "s3_bucket" {
  bucket = module.s3_bucket.bucket_id
  policy = data.aws_iam_policy_document.s3_bucket.json
}
