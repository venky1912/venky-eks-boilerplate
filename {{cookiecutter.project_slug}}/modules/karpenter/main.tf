module "karpenter" {
  source = "git::https://github.com/venky1912/venky-terraform-module-karpenter.git?ref=v0.1.1"

  cluster_name      = var.cluster_name
  region            = var.region
  oidc_provider_arn = var.oidc_provider_arn
  oidc_provider_url = var.oidc_provider_url
  node_role_arn     = var.node_role_arn

  tags = var.tags
}
