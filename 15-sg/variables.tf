variable "project_name" {
    default = "expense"
}

variable "environment" {
    default = "dev"
}


variable "common_tags" {
    default = {
        Project = "expense"
        Environment = "dev"
        Terraform = "true"
    }
}

variable "mysql_sg_tags" {
    default = {
        Resource = "Security Group"
        Component = "MySQL"
    }
}

variable "bastion_sg_tags" {
    default = {
        Resource = "Security Group"
        Component = "Bastion"
    }
}

variable "node_sg_tags" {
    default = {
        Resource = "Security Group"
        Component = "Node"
    }
}

variable "ingress_alb_sg_tags" {
    default = {
        Resource = "Security Group"
        Component = "Ingress"
    }
}

variable "eks_control_plane_sg_tags" {
    default = {
        Resource = "Security Group"
        Component = "Eks_control_plane"
    }
}

variable "parameter_tags" {
    default = {
        Resource = "SSM-Parameter-Store"
    }
}




