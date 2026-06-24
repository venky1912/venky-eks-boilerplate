include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "git::https://github.com/venky1912/venky-terraform-module-eks-addons.git?ref=v0.1.1"
}

dependency "cluster" {
  config_path = "../cluster"

  mock_outputs = {
    cluster_name = "{{ cookiecutter.project_slug }}-dev"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  cluster_name = dependency.cluster.outputs.cluster_name

  # CoreDNS, vpc-cni, and kube-proxy MUST be deployed before node groups
  addons = {
    vpc-cni = {
      resolve_conflicts_on_create = "OVERWRITE"
      configuration_values = jsonencode({
        env = {
          ENABLE_PREFIX_DELEGATION = "true"
          WARM_PREFIX_TARGET       = "1"
        }
      })
    }
    coredns = {
      resolve_conflicts_on_create = "OVERWRITE"
      configuration_values = jsonencode({
        replicaCount = 2
        affinity = {
          nodeAffinity = {
            requiredDuringSchedulingIgnoredDuringExecution = {
              nodeSelectorTerms = [{
                matchExpressions = [{
                  key      = "kubernetes.io/os"
                  operator = "In"
                  values   = ["linux"]
                }]
              }]
            }
          }
        }
        tolerations = [
          { key = "node.kubernetes.io/not-ready", operator = "Exists", effect = "NoSchedule" },
          { key = "CriticalAddonsOnly", operator = "Exists" }
        ]
      })
    }
    kube-proxy = {
      resolve_conflicts_on_create = "OVERWRITE"
    }
    aws-ebs-csi-driver = {}
    eks-pod-identity-agent = {}
  }

  tags = {
    Project     = "{{ cookiecutter.project_name }}"
    Environment = "dev"
    Owner       = "{{ cookiecutter.owner }}"
    ManagedBy   = "terragrunt"
  }
}
