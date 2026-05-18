output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.main.bucket
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.main.id
}

output "cloudfront_distribution_domain_name" {
  description = "CloudFront distribution domain name"
  value       = aws_cloudfront_distribution.main.domain_name
}

output "certificate_arn" {
  description = "ACM certificate ARN"
  value       = aws_acm_certificate.main.arn
}

output "website_url" {
  description = "Website URL"
  value       = "https://${var.domain_name}"
}

output "secondary_zone_name_servers" {
  description = "Name servers for secondary domain (update at registrar)"
  value       = aws_route53_zone.secondary.name_servers
}

output "ses_domain_identity_arn" {
  description = "ARN of the SES domain identity"
  value       = aws_sesv2_email_identity.main.arn
}

output "ses_send_policy_arn" {
  description = "ARN of the IAM managed policy granting SES send permissions"
  value       = aws_iam_policy.ses_send.arn
}

