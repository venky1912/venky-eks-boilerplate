include "root" {
  path = find_in_parent_folders("terragrunt.hcl")
}

locals {
  shared = read_terragrunt_config("${get_parent_terragrunt_dir()}/../shared.hcl")
  env    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

dependency "cluster" {
  config_path = "../cluster"
  mock_outputs = {
    cluster_name          = "mock"
    cluster_oidc_issuer_url = "https://oidc.eks.eu-west-1.amazonaws.com/id/MOCK"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "node_groups" {
  config_path = "../node-groups"
  skip_outputs = true
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../modules/karpenter"
}

inputs = {
  cluster_name      = dependency.cluster.outputs.cluster_name
  region            = local.shared.locals.region
  oidc_provider_arn = "REPLACE_WITH_OIDC_ARN"
  oidc_provider_url = replace(dependency.cluster.outputs.cluster_oidc_issuer_url, "https://", "")
  node_role_arn     = "REPLACE_WITH_INFRA_OUTPUT"

  tags = {
    Project     = local.shared.locals.project
    Environment = local.env.locals.environment
    Owner       = local.shared.locals.owner
    ManagedBy   = "terragrunt"
  }
}
