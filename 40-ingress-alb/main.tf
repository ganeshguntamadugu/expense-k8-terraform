module "ingress_alb" {
  source = "terraform-aws-modules/alb/aws"

  internal = false
  name    = "${local.instance_name}-ingress-alb"
  vpc_id  = local.vpc_id
  subnets = local.public_subnet_id
  security_groups = [local.ingress_alb_sg_id]
  create_security_group = false
  enable_deletion_protection = false

  tags = merge(
        var.common_tags,
        var.ingress_alb_tags,
        {
            Name = "${local.instance_name}-ingress-alb"
        }
    )
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = module.ingress_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/html"
      message_body = "<h1>Hello I'm from Ingress ALB HTTP</h1>"
      status_code  = "200"
    }
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = module.ingress_alb.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = local.https_certificate_id

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/html"
      message_body = "<h1>Hello I'm from Ingress ALB HTTPS</h1>"
      status_code  = "200"
    }
  }
}

resource "aws_lb_target_group" "expense" {
  name     = "${local.instance_name}-tg"
  target_type = "ip"
  port     = 80
  protocol = "HTTP"
  vpc_id   = local.vpc_id


  health_check  {
    healthy_threshold = 3
    unhealthy_threshold = 2
    path = "/"
    timeout = 4
    interval = 5
    matcher = "200-299"
    port = 80
    protocol = "HTTP"
  }
  tags = merge(
        var.common_tags,
        var.target_group_tags,
        {
            Name = "${local.instance_name}-tg"
        }
    )
}

resource "aws_lb_listener_rule" "host_based_routing" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.expense.arn
  }

  condition {
    host_header {
      values = ["expense-${var.environment}.${var.zone_name}"]
    }
  }
}

#----------------------------------------------------------------------------------------------
# # Ingress setup

# # IAM OIDC Provider
# eksctl utils associate-iam-oidc-provider \
#     --region us-east-1 \
#     --cluster expense-c \
#     --approve

# # Policies
# curl -o iam-policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v2.10.0/docs/install/iam_policy.json

# aws iam create-policy \
#     --policy-name AWSLoadBalancerControllerIAMPolicy \
#     --policy-document file://iam-policy.json

# eksctl create iamserviceaccount \
# --cluster=expense-dev \
# --namespace=kube-system \
# --name=aws-load-balancer-controller \
# --attach-policy-arn=arn:aws:iam::324860463113:policy/AWSLoadBalancerControllerIAMPolicy \
# --override-existing-serviceaccounts \
# --region us-east-1 \
# --approve

# # ALB-Drivers installation
# helm repo add eks https://aws.github.io/eks-charts

# helm upgrade --install aws-load-balancer-controller \
#   eks/aws-load-balancer-controller \
#   -n kube-system \
#   --set clusterName=expense-dev \
#   --set region=us-east-1 \
#   --set vpcId=<$VPC_ID> \
#   --set serviceAccount.create=false \
#   --set serviceAccount.name=aws-load-balancer-controller
