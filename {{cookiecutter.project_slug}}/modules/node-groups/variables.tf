variable "cluster_name" { type = string }
variable "subnet_ids" { type = list(string) }
variable "node_groups" { type = any }
variable "tags" { type = map(string) }
