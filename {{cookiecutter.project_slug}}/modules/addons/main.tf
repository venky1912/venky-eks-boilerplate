module "eks_addons" {
  source = "git::https://github.com/venky1912/venky-terraform-module-eks-addons.git?ref=v0.1.1"

  cluster_name = var.cluster_name
  addons       = var.addons
  tags         = var.tags
}
