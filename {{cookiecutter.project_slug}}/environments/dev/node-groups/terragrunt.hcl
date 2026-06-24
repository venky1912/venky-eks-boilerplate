include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "git::https://github.com/venky1912/venky-terraform-module-eks.git?ref=v0.2.1//."

  # Deploy node groups AFTER addons (CoreDNS/vpc-cni/kube-proxy must be ready)
  extra_arguments "skip_cluster" {
    commands = ["plan", "apply"]
    arguments = [
      "-target=aws_eks_node_group.this",
    ]
  }
}

dependency "cluster" {
  config_path = "../cluster"

  mock_outputs = {
    cluster_name = "{{ cookiecutter.project_slug }}-dev"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "addons" {
  config_path = "../addons"

  mock_outputs = {
    addon_arns = {}
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
  skip_outputs = true
}

dependency "infra" {
  config_path = "../../_infra_remote"

  mock_outputs = {
    private_subnet_ids  = ["subnet-1", "subnet-2", "subnet-3"]
    eks_node_role_arn   = "arn:aws:iam::123456789012:role/mock-node"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  name             = "{{ cookiecutter.project_slug }}-dev"
  cluster_version  = "{{ cookiecutter.cluster_version }}"
  cluster_role_arn = "skip"
  subnet_ids       = dependency.infra.outputs.private_subnet_ids

  cluster_type = "{{ cookiecutter.cluster_type }}"
  remote_network_config = null
  hybrid_node_role_arn  = null

  managed_node_groups = {
    general = {
      node_role_arn  = dependency.infra.outputs.eks_node_role_arn
      instance_types = ["{{ cookiecutter.node_instance_types_general }}"]
      min_size       = {{ cookiecutter.node_min_size_dev }}
      max_size       = {{ cookiecutter.node_max_size_dev }}
      desired_size   = {{ cookiecutter.node_desired_size_dev }}
      disk_size      = 50
      labels         = { workload = "general", environment = "dev" }
    }
{% if cookiecutter.enable_spot_nodes == 'yes' %}
    spot = {
      node_role_arn  = dependency.infra.outputs.eks_node_role_arn
      instance_types = [{% for t in cookiecutter.node_instance_types_spot.split(',') %}"{{ t | trim }}"{% if not loop.last %}, {% endif %}{% endfor %}]
      capacity_type  = "SPOT"
      min_size       = 0
      max_size       = {{ cookiecutter.node_max_size_dev }}
      desired_size   = {{ cookiecutter.node_desired_size_dev }}
      disk_size      = 50
      labels         = { workload = "spot", environment = "dev" }
      taints         = [{ key = "spot", effect = "NO_SCHEDULE" }]
    }
{% endif %}
  }

  tags = {
    Project     = "{{ cookiecutter.project_name }}"
    Environment = "dev"
    Owner       = "{{ cookiecutter.owner }}"
    ManagedBy   = "terragrunt"
  }
}
