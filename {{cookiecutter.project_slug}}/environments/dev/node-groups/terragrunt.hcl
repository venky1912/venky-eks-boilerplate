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

dependency "addons" {
  config_path = "../addons"
  skip_outputs = true
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../modules/node-groups"

  after_hook "verify_nodes" {
    commands = ["apply"]
    execute  = ["kubectl", "get", "nodes", "-o", "wide"]
  }
}

inputs = {
  cluster_name = dependency.cluster.outputs.cluster_name
  subnet_ids   = ["REPLACE_WITH_INFRA_OUTPUT"]

  node_groups = {
    general = {
      node_role_arn  = "REPLACE_WITH_INFRA_OUTPUT"
      instance_types = ["{{ cookiecutter.node_instance_types_general }}"]
      min_size       = local.env.locals.node_min
      max_size       = local.env.locals.node_max
      desired_size   = local.env.locals.node_desired
      disk_size      = 50
      labels         = { workload = "general", environment = local.env.locals.environment }
    }
{% if cookiecutter.enable_spot_nodes == 'yes' %}
    spot = {
      node_role_arn  = "REPLACE_WITH_INFRA_OUTPUT"
      instance_types = [{% for t in cookiecutter.node_instance_types_spot.split(',') %}"{{ t | trim }}"{% if not loop.last %}, {% endif %}{% endfor %}]
      capacity_type  = "SPOT"
      min_size       = 0
      max_size       = local.env.locals.node_max
      desired_size   = local.env.locals.node_desired
      disk_size      = 50
      labels         = { workload = "spot", environment = local.env.locals.environment }
      taints         = [{ key = "spot", effect = "NO_SCHEDULE" }]
    }
{% endif %}
  }

  tags = {
    Project     = local.shared.locals.project
    Environment = local.env.locals.environment
    Owner       = local.shared.locals.owner
    ManagedBy   = "terragrunt"
  }
}
