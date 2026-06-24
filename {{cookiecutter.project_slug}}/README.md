# {{ cookiecutter.project_name }} - EKS

## Structure

```
modules/           ← Terraform code (.tf)
  cluster/         ← EKS control plane
  addons/          ← CoreDNS, vpc-cni, kube-proxy, EBS CSI
  node-groups/     ← Managed node groups
  karpenter/       ← Karpenter autoscaler
  tags/            ← Consistent tagging
shared.hcl         ← Common defaults (cluster version, addons config)
environments/      ← Terragrunt configs per env
  dev/env.hcl      ← Dev-specific (node sizes)
  dev/cluster/
  dev/addons/
  dev/node-groups/
  dev/karpenter/
```

## Deploy Order

```
1. cluster     → EKS control plane + kubeconfig hook
2. addons      → CoreDNS, vpc-cni, kube-proxy + verify hook
3. node-groups → General + spot nodes + verify hook
4. karpenter   → Autoscaler infra (SQS, IAM, EventBridge)
```

## Usage

```bash
./scripts/create-backend.sh dev
make deploy ENV=dev
```

## Pipeline

| Trigger | Target |
|---------|--------|
| Any branch | dev |
| main | staging |
| Tag v* | prod |

## Terragrunt Hooks

| Hook | Stage | Action |
|------|-------|--------|
| kubeconfig | after cluster apply | `aws eks update-kubeconfig` |
| coredns_prefer_close | after cluster apply | Patch CoreDNS topology spread |
| verify_coredns | after addons apply | `kubectl rollout status coredns` |
| verify_kube_dns | after addons apply | `kubectl get svc kube-dns` |
| verify_nodes | after node-groups apply | `kubectl get nodes` |
