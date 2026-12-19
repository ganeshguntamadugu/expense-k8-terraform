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

variable "ingress_alb_tags" {
    default = {
        Resource = "Ingress-ALB"
    }
}

variable "zone_name" {
    default = "gangs.shop"
}

variable "parameter_tags" {
    default = {
        Resource = "SSM-Parameter-Store"
    }
}

variable "target_group_tags" {
    default = {
        Resource = "Target Group"
    }
}




