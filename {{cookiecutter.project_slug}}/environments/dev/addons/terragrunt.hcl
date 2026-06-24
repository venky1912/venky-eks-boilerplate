include "root" {
  path = find_in_parent_folders("terragrunt.hcl")
}

locals {
  shared = read_terragrunt_config("${get_parent_terragrunt_dir()}/../shared.hcl")
  env    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
}

dependency "cluster" {
  config_path = "../cluster"
  mock_outputs = { cluster_name = "mock" }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../modules/addons"

  after_hook "verify_coredns" {
    commands = ["apply"]
    execute  = ["kubectl", "rollout", "status", "deployment/coredns", "-n", "kube-system", "--timeout=120s"]
  }

  after_hook "verify_kube_dns_service" {
    commands = ["apply"]
    execute  = ["kubectl", "get", "service", "kube-dns", "-n", "kube-system"]
  }
}

inputs = {
  cluster_name = dependency.cluster.outputs.cluster_name
  addons       = local.shared.locals.addons

  tags = {
    Project     = local.shared.locals.project
    Environment = local.env.locals.environment
    Owner       = local.shared.locals.owner
    ManagedBy   = "terragrunt"
  }
}
