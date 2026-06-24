# venky-eks-boilerplate

Cruft/Cookiecutter template for deploying EKS clusters (cloud + hybrid) with Terragrunt.

## Quick Start

```bash
pip install cruft
cruft create https://github.com/venky1912/venky-eks-boilerplate
```

## Deploy Order

1. Deploy infra first: `venky-infra-boilerplate` (VPC, IAM, Security)
2. Deploy EKS: this boilerplate (cluster, addons, node groups)
3. Deploy core add-ons: `venky-eks-addons-boilerplate` (ingress, cert-manager, ArgoCD)

## Features

- EKS cluster (cloud + hybrid with SSM hybrid nodes)
- Managed add-ons deployed BEFORE nodes (CoreDNS, vpc-cni, kube-proxy)
- Multiple node groups (general + spot)
- Terragrunt pipeline with branch-based deployment:
  - Any branch = dev
  - main = staging
  - Tag = prod
- Post-deploy kubeconfig configuration
- 3 environments with skip support

## Template Variables

| Variable | Default | Description |
|----------|---------|-------------|
| project_name | my-platform | Project name |
| aws_region | eu-west-1 | AWS region |
| cluster_version | 1.30 | K8s version |
| cluster_type | cloud | cloud or hybrid |
| node_instance_types_general | m5.large | General node types |
| node_instance_types_spot | m5.large,m5a.large | Spot node types |
| enable_spot_nodes | yes | Enable spot node group |
| enable_hybrid | no | Enable hybrid nodes |
| deploy_staging | yes | Generate staging env |
| deploy_prod | yes | Generate prod env |
