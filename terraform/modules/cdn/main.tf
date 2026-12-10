# --------------------------------------------------
# CLOUDFRONT ORIGIN ACCESS CONTROL
# --------------------------------------------------

resource "aws_cloudfront_origin_access_control" "frontend" {
  name                              = "starttech-frontend-oac"
  description                       = "Origin Access Control for StartTech frontend S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# --------------------------------------------------
# CLOUDFRONT DISTRIBUTION
# --------------------------------------------------
# --------------------------------------------------
# CLOUDFRONT FUNCTION - SPA ROUTING
# --------------------------------------------------

resource "aws_cloudfront_function" "spa_rewrite" {
  name    = "starttech-spa-rewrite"
  runtime = "cloudfront-js-2.0"
  comment = "Rewrite frontend SPA routes to index.html"
  publish = true

  code = <<-EOT
function handler(event) {
    var request = event.request;
    var uri = request.uri;

    var lastSegment = uri.substring(uri.lastIndexOf("/") + 1);

    if (lastSegment.indexOf(".") === -1) {
        request.uri = "/index.html";
    }

    return request;
}
EOT
}

resource "aws_cloudfront_distribution" "main" {
  default_root_object = "index.html"
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "StartTech frontend and backend distribution"
  price_class         = "PriceClass_100"

  # --------------------------------------------------
  # S3 FRONTEND ORIGIN
  # --------------------------------------------------

  origin {
    domain_name              = var.bucket_regional_domain_name
    origin_id                = "S3-Frontend"
    origin_access_control_id = aws_cloudfront_origin_access_control.frontend.id
  }

  # --------------------------------------------------
  # ALB BACKEND ORIGIN
  # --------------------------------------------------

  origin {
    domain_name = var.alb_origin_domain_name
    origin_id   = "ALB-Backend"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  # --------------------------------------------------
  # DEFAULT CACHE BEHAVIOUR - S3 FRONTEND
  # --------------------------------------------------

  default_cache_behavior {
    target_origin_id       = "S3-Frontend"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD"]

    compress = true

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.spa_rewrite.arn
    }

  }

  # --------------------------------------------------
  # API CACHE BEHAVIOUR - ALB BACKEND
  # --------------------------------------------------

  ordered_cache_behavior {
    path_pattern           = "/api/*"
    target_origin_id       = "ALB-Backend"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = [
      "DELETE",
      "GET",
      "HEAD",
      "OPTIONS",
      "PATCH",
      "POST",
      "PUT"
    ]

    cached_methods = ["GET", "HEAD"]

    min_ttl     = 0
    default_ttl = 0
    max_ttl     = 0

    forwarded_values {
      query_string = true
      headers      = ["*"]

      cookies {
        forward = "all"
      }
    }
  }


  # --------------------------------------------------
  # DISTRIBUTION RESTRICTIONS
  # --------------------------------------------------

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # --------------------------------------------------
  # SSL CERTIFICATE
  # --------------------------------------------------

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Name        = "starttech-cloudfront"
    Environment = var.environment
    Project     = "StartTech"
    ManagedBy   = "Terraform"
  }
}

# --------------------------------------------------
# S3 BUCKET POLICY - CLOUDFRONT OAC ACCESS
# --------------------------------------------------

resource "aws_s3_bucket_policy" "frontend" {
  bucket = var.bucket_name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipalReadOnly"
        Effect = "Allow"

        Principal = {
          Service = "cloudfront.amazonaws.com"
        }

        Action = [
          "s3:GetObject"
        ]

        Resource = "${var.bucket_arn}/*"

        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.main.arn
          }
        }
      }
    ]
  })
}
