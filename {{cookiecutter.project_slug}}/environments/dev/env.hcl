locals {
  environment = "dev"
  node_min    = {{ cookiecutter.node_min_size_dev }}
  node_max    = {{ cookiecutter.node_max_size_dev }}
  node_desired = {{ cookiecutter.node_desired_size_dev }}
}
