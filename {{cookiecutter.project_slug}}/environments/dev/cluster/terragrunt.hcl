include "root" {
  path = find_in_parent_folders("terragrunt.hcl")
}

locals {
  shared = read_terragrunt_config("${get_parent_terragrunt_dir()}/../shared.hcl")
  env    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  name   = "${local.shared.locals.project}-${local.env.locals.environment}"
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../modules/cluster"

  after_hook "kubeconfig" {
    commands = ["apply"]
    execute  = ["aws", "eks", "update-kubeconfig", "--region", local.shared.locals.region, "--name", local.name]
  }

  after_hook "coredns_prefer_close" {
    commands = ["apply"]
    execute  = [
      "kubectl", "patch", "deployment", "coredns",
      "-n", "kube-system",
      "--type", "strategic",
      "-p", "{\"spec\":{\"template\":{\"spec\":{\"topologySpreadConstraints\":[{\"maxSkew\":1,\"topologyKey\":\"topology.kubernetes.io/zone\",\"whenUnsatisfiable\":\"ScheduleAnyway\",\"labelSelector\":{\"matchLabels\":{\"eks.amazonaws.com/component\":\"coredns\"}}}]}}}}"
    ]
  }
}

inputs = {
  cluster_name                   = local.name
  cluster_version                = local.shared.locals.cluster_version
  cluster_role_arn               = "REPLACE_WITH_INFRA_OUTPUT"
  subnet_ids                     = ["REPLACE_WITH_INFRA_OUTPUT"]
  security_group_ids             = ["REPLACE_WITH_INFRA_OUTPUT"]
  cluster_type                   = local.shared.locals.cluster_type
  cluster_endpoint_public_access = false
  kms_key_arn                    = "REPLACE_WITH_INFRA_OUTPUT"
{% if cookiecutter.enable_hybrid == 'yes' %}
  remote_network_config = {
    remote_node_cidrs = ["{{ cookiecutter.remote_node_cidrs }}"]
    remote_pod_cidrs  = ["{{ cookiecutter.remote_pod_cidrs }}"]
  }
  hybrid_node_role_arn = "REPLACE_WITH_HYBRID_ROLE_ARN"
{% else %}
  remote_network_config = null
  hybrid_node_role_arn  = null
{% endif %}
  tags = {
    Project     = local.shared.locals.project
    Environment = local.env.locals.environment
    Owner       = local.shared.locals.owner
    ManagedBy   = "terragrunt"
  }
}
