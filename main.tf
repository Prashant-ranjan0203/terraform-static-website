terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.6.0"
    }

     random = {
      source  = "hashicorp/random"
      version = "3.7.2"
    }
  }
}

provider "aws" {
    region = "eu-north-1"
  
}

resource "random_id" "rand_id" {
  byte_length = 8
}

resource "aws_s3_bucket" "my-web-app-bucket" {
    bucket = "my-web-app-bucket-${random_id.rand_id.hex}"
  
}


resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.my-web-app-bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
resource "aws_s3_bucket_policy" "my_web_app_policy" {
  bucket = aws_s3_bucket.my-web-app-bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "arn:aws:s3:::${aws_s3_bucket.my-web-app-bucket.id}/*"
      }
    ]
  })
}

resource "aws_s3_object" "index_html" {
  bucket = aws_s3_bucket.my-web-app-bucket.bucket
  key    = "index.html"                    # File name in the bucket
  source = "./index.html"            # Local file path
  #acl    = "public-read"                   # Optional: makes it public
  #content_type = "text/html"               # MIME type (important for browsers)
}

resource "aws_s3_object" "styles_css" {
  bucket = aws_s3_bucket.my-web-app-bucket.bucket
  key    = "styles.css"                    # File name in the bucket
  source = "./styles.css"            # Local file path
  #acl    = "public-read"                   # Optional: makes it public
  #content_type = "text/html"               # MIME type (important for browsers)
}



output "name" {
    value = random_id.rand_id.hex
  
}
