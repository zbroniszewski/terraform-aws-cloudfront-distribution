terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.57.0"
    }
  }
}

module "label_cloudfront_default_cache_policy" {
  count   = var.default_behavior.cache_policy != null && local.enabled ? 1 : 0
  source  = "cloudposse/label/null"
  version = "0.25.0"

  attributes = concat(try(module.this.attributes, []), ["default-cache-policy"])

  context = module.this.context
}

resource "aws_cloudfront_cache_policy" "default" {
  count = var.default_behavior.cache_policy != null && local.enabled ? 1 : 0

  name        = module.label_cloudfront_default_cache_policy[0].id
  comment     = "Defines the request values that should be both cached by CloudFront and forwarded to the Origin."
  default_ttl = var.default_behavior.cache_policy.default_ttl
  max_ttl     = var.default_behavior.cache_policy.max_ttl
  min_ttl     = var.default_behavior.cache_policy.min_ttl

  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = var.default_behavior.cache_policy.enable_accept_encoding_brotli
    enable_accept_encoding_gzip   = var.default_behavior.cache_policy.enable_accept_encoding_gzip
    cookies_config {
      cookie_behavior = var.default_behavior.cache_policy.cookies_config.cookie_behavior
      dynamic "cookies" {
        for_each = length(var.default_behavior.cache_policy.cookies_config.items) > 0 ? [1] : []
        content {
          items = var.default_behavior.cache_policy.cookies_config.items
        }
      }
    }
    headers_config {
      header_behavior = var.default_behavior.cache_policy.headers_config.header_behavior
      dynamic "headers" {
        for_each = length(var.default_behavior.cache_policy.headers_config.items) > 0 ? [1] : []
        content {
          items = var.default_behavior.cache_policy.headers_config.items
        }
      }
    }
    query_strings_config {
      query_string_behavior = var.default_behavior.cache_policy.query_strings_config.query_string_behavior
      dynamic "query_strings" {
        for_each = length(var.default_behavior.cache_policy.query_strings_config.items) > 0 ? [1] : []
        content {
          items = var.default_behavior.cache_policy.query_strings_config.items
        }
      }
    }
  }
}

module "label_cloudfront_default_origin_request_policy" {
  count   = var.default_behavior.origin_request_policy != null && local.enabled ? 1 : 0
  source  = "cloudposse/label/null"
  version = "0.25.0"

  attributes = concat(try(module.this.attributes, []), ["default-origin-request-policy"])

  context = module.this.context
}

resource "aws_cloudfront_origin_request_policy" "default" {
  count = var.default_behavior.origin_request_policy != null && local.enabled ? 1 : 0

  name    = module.label_cloudfront_default_origin_request_policy[0].id
  comment = "Defines the request values that should be forwarded to the Origin."
  cookies_config {
    cookie_behavior = var.default_behavior.origin_request_policy.cookies_config.cookie_behavior
    dynamic "cookies" {
      for_each = length(var.default_behavior.origin_request_policy.cookies_config.items) > 0 ? [1] : []
      content {
        items = var.default_behavior.origin_request_policy.cookies_config.items
      }
    }
  }
  headers_config {
    header_behavior = var.default_behavior.origin_request_policy.headers_config.header_behavior
    dynamic "headers" {
      for_each = length(var.default_behavior.origin_request_policy.headers_config.items) > 0 ? [1] : []
      content {
        items = var.default_behavior.origin_request_policy.headers_config.items
      }
    }
  }
  query_strings_config {
    query_string_behavior = var.default_behavior.origin_request_policy.query_strings_config.query_string_behavior
    dynamic "query_strings" {
      for_each = length(var.default_behavior.origin_request_policy.query_strings_config.items) > 0 ? [1] : []
      content {
        items = var.default_behavior.origin_request_policy.query_strings_config.items
      }
    }
  }
}

module "label_cloudfront_ordered_cache_policy" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  for_each = {
    for key, behavior in var.behaviors : key => behavior
    if local.enabled && behavior.cache_policy != null
  }

  attributes = concat(try(module.this.attributes, []), ["ordered-cache-policy", each.key])

  context = module.this.context
}

resource "aws_cloudfront_cache_policy" "ordered" {
  for_each = {
    for key, behavior in var.behaviors : key => behavior.cache_policy
    if local.enabled && behavior.cache_policy != null
  }

  name        = module.label_cloudfront_ordered_cache_policy[each.key].id
  comment     = "Defines the request values that should be both cached by CloudFront and forwarded to the Origin."
  default_ttl = each.value.default_ttl
  max_ttl     = each.value.max_ttl
  min_ttl     = each.value.min_ttl

  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = each.value.enable_accept_encoding_brotli
    enable_accept_encoding_gzip   = each.value.enable_accept_encoding_gzip
    cookies_config {
      cookie_behavior = each.value.cookies_config.cookie_behavior
      dynamic "cookies" {
        for_each = length(each.value.cookies_config.items) > 0 ? [1] : []
        content {
          items = each.value.cookies_config.items
        }
      }
    }
    headers_config {
      header_behavior = each.value.headers_config.header_behavior
      dynamic "headers" {
        for_each = length(each.value.headers_config.items) > 0 ? [1] : []
        content {
          items = each.value.headers_config.items
        }
      }
    }
    query_strings_config {
      query_string_behavior = each.value.query_strings_config.query_string_behavior
      dynamic "query_strings" {
        for_each = length(each.value.query_strings_config.items) > 0 ? [1] : []
        content {
          items = each.value.query_strings_config.items
        }
      }
    }
  }
}

module "label_cloudfront_ordered_origin_request_policy" {
  for_each = {
    for key, behavior in var.behaviors : key => behavior.origin_request_policy
    if local.enabled && behavior.origin_request_policy != null
  }

  source  = "cloudposse/label/null"
  version = "0.25.0"

  attributes = concat(try(module.this.attributes, []), ["origin-request-policy", each.key])

  context = module.this.context
}

resource "aws_cloudfront_origin_request_policy" "ordered" {
  for_each = {
    for key, behavior in var.behaviors : key => behavior.origin_request_policy
    if local.enabled && behavior.origin_request_policy != null
  }

  name    = module.label_cloudfront_ordered_origin_request_policy[each.key].id
  comment = "Defines the request values that should be forwarded to the Origin."
  cookies_config {
    cookie_behavior = each.value.cookies_config.cookie_behavior
    dynamic "cookies" {
      for_each = length(each.value.cookies_config.items) > 0 ? [1] : []
      content {
        items = each.value.cookies_config.items
      }
    }
  }
  headers_config {
    header_behavior = each.value.headers_config.header_behavior
    dynamic "headers" {
      for_each = length(each.value.headers_config.items) > 0 ? [1] : []
      content {
        items = each.value.headers_config.items
      }
    }
  }
  query_strings_config {
    query_string_behavior = each.value.query_strings_config.query_string_behavior
    dynamic "query_strings" {
      for_each = length(each.value.query_strings_config.items) > 0 ? [1] : []
      content {
        items = each.value.query_strings_config.items
      }
    }
  }
}

module "label_cloudfront_origin_access_control" {
  for_each = {
    for key, origin in var.origins : key => origin.origin_access_control
    if origin.origin_access_control != null && local.enabled
  }
  source  = "cloudposse/label/null"
  version = "0.25.0"

  attributes = concat(try(module.this.attributes, []), [each.key])

  context = module.this.context
}

resource "aws_cloudfront_origin_access_control" "default" {
  for_each = {
    for key, origin in var.origins : key => origin.origin_access_control
    if origin.origin_access_control != null && local.enabled
  }

  name = module.label_cloudfront_origin_access_control[each.key].id

  description                       = each.value["description"]
  origin_access_control_origin_type = each.value["origin_type"]
  signing_behavior                  = each.value["signing_behavior"]
  signing_protocol                  = each.value["signing_protocol"]
}

module "label_cloudfront_function" {
  for_each = local.cloudfront_function_associations
  source   = "cloudposse/label/null"
  version  = "0.25.0"

  attributes = concat(try(module.this.attributes, []), [each.key])

  context = module.this.context
}

resource "aws_cloudfront_function" "default" {
  for_each = local.cloudfront_function_associations
  name     = module.label_cloudfront_function[each.key].id
  runtime  = each.value.runtime
  comment  = each.value.description
  publish  = each.value.publish
  code     = each.value.code
}

module "label_lambda_function" {
  for_each = local.lambda_function_associations
  source   = "cloudposse/label/null"
  version  = "0.25.0"

  attributes = concat(try(module.this.attributes, []), [each.key])

  context = module.this.context
}

module "lambda_function" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "~> 4.0"

  for_each = local.lambda_function_associations

  function_name  = module.label_lambda_function[each.key].id
  artifacts_dir  = each.value.artifacts_dir
  description    = each.value.description
  source_path    = each.value.source_path
  runtime        = each.value.runtime
  handler        = each.value.handler
  lambda_at_edge = each.value.lambda_at_edge
}

resource "aws_cloudfront_distribution" "default" {
  count = local.enabled ? 1 : 0

  enabled             = var.distribution_enabled
  aliases             = var.alternate_domain_names
  is_ipv6_enabled     = var.ipv6_enabled
  comment             = local.comment
  default_root_object = var.default_root_object
  price_class         = var.price_class
  http_version        = var.http_version
  web_acl_id          = var.web_acl_id

  dynamic "logging_config" {
    for_each = local.use_logging ? [var.logging_config] : []
    content {
      bucket          = logging_config.value.bucket
      prefix          = lookup(logging_config.value, "prefix", null)
      include_cookies = lookup(logging_config.value, "include_cookies", null)
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = var.geo_restriction_type
      locations        = var.geo_restriction_locations
    }
  }

  viewer_certificate {
    acm_certificate_arn            = local.use_default_cloudfront_certificate ? null : var.acm_certificate_arn
    minimum_protocol_version       = local.use_default_cloudfront_certificate ? null : "TLSv1.2_2021"
    ssl_support_method             = local.use_default_cloudfront_certificate ? null : "sni-only"
    cloudfront_default_certificate = local.use_default_cloudfront_certificate
  }

  dynamic "origin" {
    for_each = var.origins
    content {
      origin_id                = origin.value.name
      domain_name              = origin.value.domain
      origin_path              = origin.value.origin_path
      origin_access_control_id = try(coalesce(origin.value.origin_access_control_id, aws_cloudfront_origin_access_control.default[origin.key].id), null)

      dynamic "s3_origin_config" {
        for_each = origin.value.s3_origin_config != null ? [origin.value.s3_origin_config] : []
        content {
          origin_access_identity = try(s3_origin_config.value.origin_access_identity, null)
        }
      }

      dynamic "custom_origin_config" {
        for_each = origin.value.custom_origin_config != null ? [origin.value.custom_origin_config] : []
        content {
          http_port              = try(custom_origin_config.value.http_port, 80)
          https_port             = try(custom_origin_config.value.http_port, 443)
          origin_protocol_policy = try(custom_origin_config.value.origin_protocol_policy, "https-only")
          origin_ssl_protocols   = try(custom_origin_config.value.origin_ssl_protocols, ["TLSv1.2"])
        }
      }

      dynamic "custom_header" {
        for_each = origin.value.custom_headers != null ? origin.value.custom_headers : []
        content {
          name  = custom_header.value.name
          value = custom_header.value.value
        }
      }
    }
  }

  default_cache_behavior {
    target_origin_id = var.default_behavior.origin_id
    allowed_methods  = var.default_behavior.allowed_methods
    cached_methods   = var.default_behavior.cached_methods

    viewer_protocol_policy = var.default_behavior.viewer_protocol_policy
    compress               = var.default_behavior.compress

    cache_policy_id            = var.default_behavior.cache_policy_id != null ? var.default_behavior.cache_policy_id : try(aws_cloudfront_cache_policy.default[0].id, null)
    origin_request_policy_id   = var.default_behavior.origin_request_policy_id != null ? var.default_behavior.origin_request_policy_id : try(aws_cloudfront_origin_request_policy.default[0].id, null)
    response_headers_policy_id = var.default_behavior.response_headers_policy_id

    dynamic "function_association" {
      for_each = var.default_behavior.function_associations
      iterator = f

      content {
        event_type   = f.key
        function_arn = aws_cloudfront_function.default["default-${f.key}"].arn
      }
    }

    dynamic "lambda_function_association" {
      for_each = var.default_behavior.lambda_function_associations
      iterator = l

      content {
        event_type   = l.key
        lambda_arn   = module.lambda_function["default-${l.key}"].lambda_function_qualified_arn
        include_body = l.value.include_body
      }
    }
  }

  dynamic "ordered_cache_behavior" {
    for_each = var.behaviors

    content {
      path_pattern               = ordered_cache_behavior.value.path
      target_origin_id           = ordered_cache_behavior.value.origin_id
      allowed_methods            = ordered_cache_behavior.value.allowed_methods
      cached_methods             = ordered_cache_behavior.value.cached_methods
      viewer_protocol_policy     = ordered_cache_behavior.value.viewer_protocol_policy
      compress                   = ordered_cache_behavior.value.compress
      cache_policy_id            = ordered_cache_behavior.value.cache_policy_id != null ? ordered_cache_behavior.value.cache_policy_id : try(aws_cloudfront_cache_policy.ordered[ordered_cache_behavior.key].id, null)
      origin_request_policy_id   = ordered_cache_behavior.value.origin_request_policy_id != null ? ordered_cache_behavior.value.origin_request_policy_id : try(aws_cloudfront_origin_request_policy.ordered[ordered_cache_behavior.key].id, null)
      response_headers_policy_id = ordered_cache_behavior.value.response_headers_policy_id

      dynamic "function_association" {
        for_each = ordered_cache_behavior.value.function_associations
        iterator = f

        content {
          event_type   = f.key
          function_arn = aws_cloudfront_function.default["ordered-${ordered_cache_behavior.key}-${f.key}"].arn
        }
      }

      dynamic "lambda_function_association" {
        for_each = ordered_cache_behavior.value.lambda_function_associations
        iterator = l

        content {
          event_type   = l.key
          lambda_arn   = module.lambda_function["ordered-${ordered_cache_behavior.key}-${l.key}"].lambda_function_qualified_arn
          include_body = l.value.include_body
        }
      }
    }
  }
}
