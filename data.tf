data "aws_cloudfront_cache_policy" "site" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_origin_request_policy" "site" {
  name = "Managed-AllViewer"
}

data "aws_region" "current" {}
