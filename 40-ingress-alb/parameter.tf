resource "aws_ssm_parameter" "ingress_alb_listerner_id" {
    name  = "/${var.project_name}/${var.environment}/ingress-alb-listerner-id"
    type  = "String"
    value = aws_lb_listener.https.arn

    tags = merge(
    var.common_tags,
    var.parameter_tags,
        {
            Name = "${var.project_name}-${var.environment}-ingress-alb-listerner-id"
        }
    )
}