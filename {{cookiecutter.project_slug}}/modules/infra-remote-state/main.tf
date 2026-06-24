variable "infra_state_bucket" {
  type = string
}

variable "infra_state_region" {
  type = string
}

data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = var.infra_state_bucket
    key    = "environments/dev/vpc/terraform.tfstate"
    region = var.infra_state_region
  }
}

data "terraform_remote_state" "iam" {
  backend = "s3"
  config = {
    bucket = var.infra_state_bucket
    key    = "environments/dev/iam/terraform.tfstate"
    region = var.infra_state_region
  }
}

data "terraform_remote_state" "security" {
  backend = "s3"
  config = {
    bucket = var.infra_state_bucket
    key    = "environments/dev/security/terraform.tfstate"
    region = var.infra_state_region
  }
}

output "vpc_id" {
  value = data.terraform_remote_state.vpc.outputs.vpc_id
}

output "private_subnet_ids" {
  value = data.terraform_remote_state.vpc.outputs.private_subnet_ids
}

output "eks_cluster_role_arn" {
  value = data.terraform_remote_state.iam.outputs.role_arns["eks-cluster"]
}

output "eks_node_role_arn" {
  value = data.terraform_remote_state.iam.outputs.role_arns["eks-node"]
}

output "eks_cluster_sg_id" {
  value = data.terraform_remote_state.security.outputs.security_group_ids["eks-cluster"]
}

output "eks_kms_key_arn" {
  value = data.terraform_remote_state.security.outputs.kms_key_arns["eks"]
}
