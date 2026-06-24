# {{ cookiecutter.project_name }} - EKS Cluster

EKS cluster deployment for **{{ cookiecutter.project_name }}** using Terragrunt.

## Prerequisites

- Infrastructure deployed via [venky-infra-boilerplate](https://github.com/venky1912/venky-infra-boilerplate)
- Terraform >= 1.5.0, Terragrunt >= 0.68, kubectl >= 1.28, AWS CLI >= 2.x

## Deploy Order

```
1. cluster   → EKS control plane
2. addons    → CoreDNS, vpc-cni, kube-proxy (BEFORE nodes)
3. node-groups → Managed node groups (general + spot)
```

## Usage

```bash
# Create state backend
./scripts/create-backend.sh dev

# Deploy (in order)
make deploy ENV=dev

# Or step by step:
make plan ENV=dev
make deploy ENV=dev
make kubeconfig ENV=dev
```

## Pipeline

| Trigger | Target |
|---------|--------|
| Any branch push | Deploy **dev** |
| Merge to main | Deploy **staging** |
| Tag v* | Deploy **prod** |

## Configuration

| Setting | Value |
|---------|-------|
| Cluster Version | {{ cookiecutter.cluster_version }} |
| Cluster Type | {{ cookiecutter.cluster_type }} |
| General Nodes | {{ cookiecutter.node_instance_types_general }} |
{% if cookiecutter.enable_spot_nodes == 'yes' %}| Spot Nodes | {{ cookiecutter.node_instance_types_spot }} |{% endif %}
{% if cookiecutter.enable_hybrid == 'yes' %}| Hybrid Nodes | enabled ({{ cookiecutter.remote_node_cidrs }}) |{% endif %}
