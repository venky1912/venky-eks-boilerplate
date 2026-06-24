module "eks" {
  source = "git::https://github.com/venky1912/venky-terraform-module-eks.git?ref=v0.2.1"

  name             = var.cluster_name
  cluster_version  = var.cluster_version
  cluster_role_arn = var.cluster_role_arn
  subnet_ids       = var.subnet_ids
  security_group_ids = var.security_group_ids

  cluster_type                    = var.cluster_type
  cluster_endpoint_private_access = true
  cluster_endpoint_public_access  = var.cluster_endpoint_public_access
  cluster_encryption_kms_key_arn  = var.kms_key_arn

  remote_network_config = var.remote_network_config
  hybrid_node_role_arn  = var.hybrid_node_role_arn

  managed_node_groups = {}

  tags = var.tags
}
