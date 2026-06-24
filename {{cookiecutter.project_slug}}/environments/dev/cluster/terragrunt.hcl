include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "git::https://github.com/venky1912/venky-terraform-module-eks.git?ref=v0.2.1"
}

dependency "infra" {
  config_path = "../../_infra_remote"

  mock_outputs = {
    vpc_id              = "vpc-mock"
    private_subnet_ids  = ["subnet-1", "subnet-2", "subnet-3"]
    eks_cluster_sg_id   = "sg-mock"
    eks_cluster_role_arn = "arn:aws:iam::123456789012:role/mock"
    eks_node_role_arn   = "arn:aws:iam::123456789012:role/mock-node"
    eks_kms_key_arn     = "arn:aws:kms:eu-west-1:123456789012:key/mock"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  name             = "{{ cookiecutter.project_slug }}-dev"
  cluster_version  = "{{ cookiecutter.cluster_version }}"
  cluster_role_arn = dependency.infra.outputs.eks_cluster_role_arn
  subnet_ids       = dependency.infra.outputs.private_subnet_ids
  security_group_ids = [dependency.infra.outputs.eks_cluster_sg_id]

  cluster_type                    = "{{ cookiecutter.cluster_type }}"
  cluster_endpoint_private_access = true
  cluster_endpoint_public_access  = false
  cluster_encryption_kms_key_arn  = dependency.infra.outputs.eks_kms_key_arn
{% if cookiecutter.enable_hybrid == 'yes' %}
  remote_network_config = {
    remote_node_cidrs = ["{{ cookiecutter.remote_node_cidrs }}"]
    remote_pod_cidrs  = ["{{ cookiecutter.remote_pod_cidrs }}"]
  }
  hybrid_node_role_arn = dependency.hybrid_node_role.outputs.role_arn
{% else %}
  remote_network_config = null
  hybrid_node_role_arn  = null
{% endif %}
  managed_node_groups = {}

  tags = {
    Project     = "{{ cookiecutter.project_name }}"
    Environment = "dev"
    Owner       = "{{ cookiecutter.owner }}"
    ManagedBy   = "terragrunt"
  }
}
