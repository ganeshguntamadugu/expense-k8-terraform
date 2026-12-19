#Route53
resource "aws_route53_record" "ingress_alb" {
  zone_id = data.aws_route53_zone.expense.zone_id
  name    = "expense-${var.environment}"
  type    = "A"
  #ttl     = 1
  allow_overwrite = true

  alias {
    name                   = module.ingress_alb.dns_name
    zone_id                = module.ingress_alb.zone_id
    evaluate_target_health = true
  }
}