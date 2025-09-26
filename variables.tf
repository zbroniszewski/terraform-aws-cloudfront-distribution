variable "comment" {
  description = "A short description to describe the distribution."
  type        = string
  default     = null
  validation {
    condition     = length(try(coalesce(var.comment), "")) <= 128
    error_message = <<-EOT
      `comment` cannot be greater than 128 characters.
    EOT
  }
}

variable "distribution_enabled" {
  description = <<-EOT
    Whether or not the distribution is enabled to accept and respond to requests.
  EOT
  type        = bool
  default     = true
}

variable "default_root_object" {
  description = <<-EOT
    The origin object that CloudFront will return when a user requests the root URL (`/`) for your distribution.
  EOT
  type        = string
  default     = null
  validation {
    condition     = !startswith(try(coalesce(var.default_root_object), ""), "/")
    error_message = <<-EOT
      The default root object cannot begin with `/`. Remove the leading forward slash.
    EOT
  }
}

variable "default_behavior" {
  description = "Default cache behavior for the distribution."
  type = object({
    origin_id                  = string
    allowed_methods            = optional(list(string), ["HEAD", "GET"])
    cached_methods             = optional(list(string), ["HEAD", "GET"])
    viewer_protocol_policy     = optional(string, "redirect-to-https")
    compress                   = optional(bool, true)
    cache_policy_id            = optional(string, null)
    origin_request_policy_id   = optional(string)
    response_headers_policy_id = optional(string)
    cache_policy = optional(object({
      default_ttl                   = optional(number, 10)
      min_ttl                       = optional(number, 0)
      max_ttl                       = optional(number, 31536000)
      enable_accept_encoding_brotli = optional(bool, true)
      enable_accept_encoding_gzip   = optional(bool, true)
      cookies_config = optional(object({
        cookie_behavior = optional(string, "none")
        items           = optional(list(string), [])
      }), {})
      headers_config = optional(object({
        header_behavior = optional(string, "none")
        items           = optional(list(string), [])
      }), {})
      query_strings_config = optional(object({
        query_string_behavior = optional(string, "none")
        items                 = optional(list(string), [])
      }), {})
    }), null)
    origin_request_policy = optional(object({
      cookies_config = optional(object({
        cookie_behavior = optional(string, "none")
        items           = optional(list(string), [])
      }))
      headers_config = optional(object({
        header_behavior = optional(string, "none")
        items           = optional(list(string), [])
      }))
      query_strings_config = optional(object({
        query_string_behavior = optional(string, "none")
        items                 = optional(list(string), [])
      }))
    }))
    lambda_function_associations = optional(map(object({
      artifacts_dir  = optional(string, "builds")
      description    = optional(string)
      include_body   = optional(bool, false)
      source_path    = string
      runtime        = string
      handler        = string
      lambda_at_edge = optional(bool, true)
    })), {})
    function_associations = optional(map(object({
      code        = string
      description = optional(string)
      publish     = optional(bool, true)
      runtime     = optional(string, "cloudfront-js-1.0")
    })), {})
  })
  validation {
    condition = anytrue([
      var.default_behavior.cache_policy_id == null && var.default_behavior.cache_policy != null,
      var.default_behavior.cache_policy_id != null && var.default_behavior.cache_policy == null
    ])
    error_message = <<EOT
      One of `cache_policy_id` or `cache_policy` must be set, but not both.
    EOT
  }
}

variable "behaviors" {
  description = "Map of CloudFront cache behaviors for the distribution."
  type = list(object({
    path                       = string
    origin_id                  = string
    allowed_methods            = optional(list(string), ["HEAD", "GET"])
    cached_methods             = optional(list(string), ["HEAD", "GET"])
    viewer_protocol_policy     = optional(string, "redirect-to-https")
    compress                   = optional(bool, true)
    cache_policy_id            = optional(string, null)
    origin_request_policy_id   = optional(string)
    response_headers_policy_id = optional(string)
    cache_policy = optional(object({
      default_ttl                   = optional(number, 10)
      min_ttl                       = optional(number, 0)
      max_ttl                       = optional(number, 31536000)
      enable_accept_encoding_brotli = optional(bool, true)
      enable_accept_encoding_gzip   = optional(bool, true)
      cookies_config = optional(object({
        cookie_behavior = optional(string, "none")
        items           = optional(list(string), [])
      }), {})
      headers_config = optional(object({
        header_behavior = optional(string, "none")
        items           = optional(list(string), [])
      }), {})
      query_strings_config = optional(object({
        query_string_behavior = optional(string, "none")
        items                 = optional(list(string), [])
      }), {})
    }), null)
    origin_request_policy = optional(object({
      cookies_config = optional(object({
        cookie_behavior = optional(string, "none")
        items           = optional(list(string), [])
      }))
      headers_config = optional(object({
        header_behavior = optional(string, "none")
        items           = optional(list(string), [])
      }))
      query_strings_config = optional(object({
        query_string_behavior = optional(string, "none")
        items                 = optional(list(string), [])
      }))
    }))
    lambda_function_associations = optional(map(object({
      artifacts_dir  = optional(string, "builds")
      description    = optional(string)
      include_body   = optional(bool, false)
      source_path    = string
      runtime        = string
      handler        = string
      lambda_at_edge = optional(bool, true)
    })), {})
    function_associations = optional(map(object({
      code    = string
      comment = optional(string)
      publish = optional(bool, true)
      runtime = optional(string, "cloudfront-js-1.0")
    })), {})
  }))
  default = []
  validation {
    condition = alltrue([
      for behavior in var.behaviors : anytrue([
        behavior.cache_policy_id == null && behavior.cache_policy != null,
        behavior.cache_policy_id != null && behavior.cache_policy == null
      ])
    ])
    error_message = <<EOT
      One of `cache_policy_id` or `cache_policy` must be set, but not both.
    EOT
  }
  validation {
    condition = alltrue([
      for behavior in var.behaviors : behavior.origin_request_policy_id == null || behavior.origin_request_policy == null
    ])
    error_message = <<EOT
      Cannot specify both `origin_request_policy_id` and `origin_request_policy`.
      Use one or the other.
    EOT
  }
}

variable "alternate_domain_names" {
  type        = list(string)
  description = "Extra CNAMEs (alternate domain names), if any, for this distribution."
  default     = null
}

variable "acm_certificate_arn" {
  type        = string
  description = "The ARN of the AWS ACM certificate to associate with this distribution."
  default     = null
}

variable "minimum_protocol_version" {
  description = <<-EOT
    The minimum TLS protocol version that the CloudFront distribution supports.
  EOT
  type        = string
  default     = null
}

# variable "cf_origin_req_env_vars" {
#   type        = map(any)
#   description = "Environment variables for CloudFront Origin request Lambda@Edge."
# }

variable "ipv6_enabled" {
  type        = bool
  description = "Whether or not IPv6 should be enabled for this distribution."
  default     = false
}

variable "origins" {
  type = map(object({
    name                     = string
    domain                   = string
    origin_path              = optional(string)
    origin_access_control_id = optional(string)
    origin_access_control = optional(object({
      description      = optional(string)
      origin_type      = string
      signing_behavior = string
      signing_protocol = string
    }))
    s3_origin_config = optional(object({
      origin_access_identity = string
    }))
    custom_origin_config = optional(object({
      http_port                = optional(number, 80)
      https_port               = optional(number, 443)
      origin_protocol_policy   = string
      origin_ssl_protocols     = optional(list(string), ["TLSv1.2"])
      origin_keepalive_timeout = optional(number, 60)
    }))
    custom_headers = optional(list(object({
      name  = string
      value = string
    })))
  }))

  default = {
    "example" = {
      name   = "hello"
      domain = "example.com"
    }
  }

  validation {
    condition = !alltrue([
      can(var.origins.s3_origin_config),
      can(var.origins.custom_origin_config)
    ])
    error_message = <<-EOT
      Cannot specify both `s3_origin_config` and `custom_origin_config`.
      Use one or the other.
    EOT
  }

  validation {
    condition = !alltrue([
      can(var.origins.origin_access_control_id),
      can(var.origins.s3_origin_config)
    ])
    error_message = <<-EOT
      Cannot specify both `origin_access_control_id` and `s3_origin_config`.
      Use one or the other.
    EOT
  }

  validation {
    condition = !alltrue([
      can(var.origins.origin_access_control_id),
      can(var.origins.custom_origin_config)
    ])
    error_message = <<EOT
      Cannot specify both `origin_access_control_id` and `custom_origin_config`.
      Use one or the other.
    EOT
  }
}

variable "geo_restriction_type" {
  type = string
  validation {
    condition = anytrue([
      var.geo_restriction_type == "none",
      var.geo_restriction_type == "whitelist",
      var.geo_restriction_type == "blacklist"
    ])
    error_message = <<EOT
      Invalid Geo restriction type provided. Expected one of: [`none`, `whitelist`, `blacklist`].
    EOT
  }
  default = "none"
}

variable "geo_restriction_locations" {
  type = list(string)
  validation {
    condition = can([for country_code in var.geo_restriction_locations :
      regex("^[A-Z]{2}$", country_code)
    ])
    error_message = <<EOT
      Invalid Geo restriction locations provided. Please see: https://www.iso.org/obp/ui/#search/code/ for a list
      of valid ISO 3166-1-alpha-2 codes.
    EOT
  }
  default = []
}

variable "price_class" {
  type        = string
  description = <<EOT
    Price class for this distribution. Determines which geographic regions CloudFront will serve content from.
    One of: `PriceClass_100`, `PriceClass_200`, `PriceClass_All`
  EOT
  default     = "PriceClass_100"
  validation {
    condition = anytrue([
      var.price_class == "PriceClass_100",
      var.price_class == "PriceClass_200",
      var.price_class == "PriceClass_All"
    ])
    error_message = <<EOT
      Invalid price class provided. Expected one of: [`PriceClass_100`, `PriceClass_200`, `PriceClass_All`].
    EOT
  }
}

variable "http_version" {
  type        = string
  description = <<EOT
    The version of the HTTP protocol that CloudFront uses to communicate with viewers.
    One of: `http1.1`, `http2`, `http2and3`, `http3`
  EOT
  default     = "http2"
  validation {
    condition = anytrue([
      var.http_version == "http1.1",
      var.http_version == "http2",
      var.http_version == "http2and3",
      var.http_version == "http3"
    ])
    error_message = <<EOT
      Invalid HTTP version provided. Expected one of: [`http1.1`, `http2`, `http2and3`, `http3`].
    EOT
  }
}

variable "logging_config" {
  type = object({
    bucket          = string
    prefix          = optional(string)
    include_cookies = optional(bool, false)
    enabled         = optional(bool, true)
  })
  description = "Logging configuration for this distribution."
  default     = null
}

variable "web_acl_id" {
  description = <<-DOC
    Unique identifier of the AWS WAF web ACL to associate with this distribution.
    For WAFv2, use the ACL ARN. For WAF Classic, use the ACL ID.
  DOC
  type        = string
  default     = null
  nullable    = true
}
