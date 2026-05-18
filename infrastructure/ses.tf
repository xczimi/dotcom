# SES domain identity for xczimi.com with Easy DKIM
resource "aws_sesv2_email_identity" "main" {
  email_identity = local.domain_name

  dkim_signing_attributes {
    next_signing_key_length = "RSA_2048_BIT"
  }
}

# Custom MAIL FROM subdomain (bounce.xczimi.com)
# Not "mail.xczimi.com" - that name holds a legacy Google Workspace
# vanity-URL CNAME (ghs.google.com), and a CNAME cannot coexist with the
# MX/TXT records SES requires here.
resource "aws_sesv2_email_identity_mail_from_attributes" "main" {
  email_identity         = aws_sesv2_email_identity.main.email_identity
  mail_from_domain       = "bounce.${local.domain_name}"
  behavior_on_mx_failure = "USE_DEFAULT_VALUE"
}

# Easy DKIM - 3 CNAME records
resource "aws_route53_record" "ses_dkim" {
  count   = 3
  zone_id = aws_route53_zone.main.zone_id
  name    = "${aws_sesv2_email_identity.main.dkim_signing_attributes[0].tokens[count.index]}._domainkey.${local.domain_name}"
  type    = "CNAME"
  ttl     = 600
  records = ["${aws_sesv2_email_identity.main.dkim_signing_attributes[0].tokens[count.index]}.dkim.amazonses.com"]
}

# MAIL FROM - MX record
resource "aws_route53_record" "ses_mail_from_mx" {
  zone_id = aws_route53_zone.main.zone_id
  name    = aws_sesv2_email_identity_mail_from_attributes.main.mail_from_domain
  type    = "MX"
  ttl     = 600
  records = ["10 feedback-smtp.ca-central-1.amazonses.com"]
}

# MAIL FROM - SPF TXT record (on the mail subdomain)
resource "aws_route53_record" "ses_mail_from_spf" {
  zone_id = aws_route53_zone.main.zone_id
  name    = aws_sesv2_email_identity_mail_from_attributes.main.mail_from_domain
  type    = "TXT"
  ttl     = 600
  records = ["v=spf1 include:amazonses.com -all"]
}

# DMARC - monitor only, no rua reporting
resource "aws_route53_record" "dmarc" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "_dmarc.${local.domain_name}"
  type    = "TXT"
  ttl     = 600
  records = ["v=DMARC1; p=none; fo=1"]
}

# Shared IAM managed policy - any app role attaches this to send as *@xczimi.com
resource "aws_iam_policy" "ses_send" {
  name        = "${local.domain_name}-ses-send"
  description = "Allows sending email via SES from any *@${local.domain_name} address"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "SendScopedToDomain"
        Effect   = "Allow"
        Action   = ["ses:SendEmail", "ses:SendRawEmail"]
        Resource = "*"
        Condition = {
          StringLike = {
            "ses:FromAddress" = "*@${local.domain_name}"
          }
        }
      }
    ]
  })
}
