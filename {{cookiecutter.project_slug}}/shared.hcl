# Common defaults shared across all environments
locals {
  project        = "{{ cookiecutter.project_slug }}"
  owner          = "{{ cookiecutter.owner }}"
  region         = "{{ cookiecutter.aws_region }}"
  cluster_version = "{{ cookiecutter.cluster_version }}"
  cluster_type    = "{{ cookiecutter.cluster_type }}"

  # Addons deployed BEFORE node groups
  addons = {
    vpc-cni = {
      resolve_conflicts_on_create = "OVERWRITE"
      configuration_values = jsonencode({
        env = { ENABLE_PREFIX_DELEGATION = "true", WARM_PREFIX_TARGET = "1" }
      })
    }
    coredns = {
      resolve_conflicts_on_create = "OVERWRITE"
      configuration_values = jsonencode({
        replicaCount = 2
        tolerations = [
          { key = "node.kubernetes.io/not-ready", operator = "Exists", effect = "NoSchedule" },
          { key = "CriticalAddonsOnly", operator = "Exists" }
        ]
      })
    }
    kube-proxy = {
      resolve_conflicts_on_create = "OVERWRITE"
    }
    aws-ebs-csi-driver     = {}
    eks-pod-identity-agent = {}
  }
}
