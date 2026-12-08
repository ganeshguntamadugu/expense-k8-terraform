resource "aws_ssm_parameter" "mysql_sg_id" {
    name  = "/${var.project_name}/${var.environment}/mysql-sg-id"
    type  = "String"
    value = module.mysql_sg.sg_id

    tags = merge(
    var.common_tags,
    var.parameter_tags,
        {
            Name = "${var.project_name}-${var.environment}-mysql-sg-id"
        }
    )
}

resource "aws_ssm_parameter" "bastion_sg_id" {
    name  = "/${var.project_name}/${var.environment}/bastion-sg-id"
    type  = "String"
    value = module.bastion_sg.sg_id

    tags = merge(
    var.common_tags,
    var.parameter_tags,
        {
            Name = "${var.project_name}-${var.environment}-bastion-sg-id"
        }
    )
}

resource "aws_ssm_parameter" "node_sg_id" {
    name  = "/${var.project_name}/${var.environment}/node-sg-id"
    type  = "String"
    value = module.node_sg.sg_id

    tags = merge(
    var.common_tags,
    var.parameter_tags,
        {
            Name = "${var.project_name}-${var.environment}-node-sg-id"
        }
    )
}

resource "aws_ssm_parameter" "ingress_alb_sg_id" {
    name  = "/${var.project_name}/${var.environment}/ingress-alb-sg-id"
    type  = "String"
    value = module.ingress_alb_sg.sg_id

    tags = merge(
    var.common_tags,
    var.parameter_tags,
        {
            Name = "${var.project_name}-${var.environment}-ingress-alb-sg-id"
        }
    )
}

resource "aws_ssm_parameter" "eks_control_plane_sg_id" {
    name  = "/${var.project_name}/${var.environment}/eks-control-plane-sg-id"
    type  = "String"
    value = module.eks_control_plane_sg.sg_id

    tags = merge(
    var.common_tags,
    var.parameter_tags,
        {
            Name = "${var.project_name}-${var.environment}-eks-control-plane-sg-id"
        }
    )
}
