module "tags" {
  source = "git::https://github.com/venky1912/venky-terraform-module-tags.git?ref=v0.1.0"

  project     = var.project
  environment = var.environment
  owner       = var.owner
  region      = var.region
  criticality = var.criticality
  cluster_name = var.cluster_name
}
