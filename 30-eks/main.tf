resource "aws_key_pair" "eks" {
  key_name   = "eks"
  public_key = file("~/devops/linux.pub")
  # ~ means windows home directory
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  # EKS Cluster
  name    = "${var.project_name}-${var.environment}" # Cluster name
  kubernetes_version = "1.35"

  endpoint_public_access  = true

  # To adds the current caller identity as an administrator via cluster access entry
  # The user which you used to create cluster will get admin access
  enable_cluster_creator_admin_permissions = true

  addons = {
  coredns = {
    most_recent = true
  }
  eks-pod-identity-agent = {
    most_recent    = true
    before_compute = true
  }
  kube-proxy = {
    most_recent = true
  }
  vpc-cni = {
    most_recent    = true
    before_compute = true
  }
}

  vpc_id                   = data.aws_ssm_parameter.vpc_id.value
  subnet_ids               = local.private_subnet_ids
  control_plane_subnet_ids = local.private_subnet_ids

  create_security_group = false
  security_group_id     = local.eks_control_plane_sg_id

  create_node_security_group = false
  node_security_group_id     = local.node_sg_id

  # EKS Managed Node Group(s)
  eks_managed_node_groups = {
    expense_blue = {
      min_size      = 2
      max_size      = 10
      desired_size  = 2
      instance_types = ["m5.large", "m5a.large", "m4.large", "m6i.large"]
      # capacity_type = "SPOT"
      iam_role_additional_policies = {
        AmazonEBSCSIDriverPolicy          = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
        AmazonElasticFileSystemFullAccess = "arn:aws:iam::aws:policy/service-role/AmazonEFSCSIDriverPolicy"
        ElasticLoadBalancingFullAccess = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
      }
      # EKS takes AWS Linux 2 as it's OS to the nodes
      key_name = aws_key_pair.eks.key_name
    }

    # expense_green = {
    #   min_size      = 2
    #   max_size      = 10
    #   desired_size  = 2
    #   instance_types = ["m5.large", "m5a.large", "m4.large", "m6i.large"]
    #   # capacity_type = "SPOT"
    #   iam_role_additional_policies = {
    #     AmazonEBSCSIDriverPolicy          = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
    #     AmazonElasticFileSystemFullAccess = "arn:aws:iam::aws:policy/service-role/AmazonEFSCSIDriverPolicy"
    #     ElasticLoadBalancingFullAccess = "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"
    #   }
    #   # EKS takes AWS Linux 2 as it's OS to the nodes
    #   key_name = aws_key_pair.eks.key_name
    # }
  }
  tags = merge(
        var.common_tags,
        var.eks_tags,
        {
            Name = "${local.instance_name}-eks"
        }
    )
}