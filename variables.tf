variable "cluster_name" {
  description = "Name of the EKS cluster. Used as the cluster name and as a prefix for the IAM roles this module creates."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS control plane (e.g. \"1.34\"). Defaults to a currently standard-supported EKS version; pin this explicitly in production to control upgrade timing."
  type        = string
  default     = "1.34"
}

variable "subnet_ids" {
  description = <<-EOT
    List of subnet IDs for the EKS control plane (vpc_config) and, by default, for
    every managed node group. This module does NOT create a VPC or subnets — it
    consumes subnet IDs from an existing network, e.g. the public/private subnet
    outputs of this catalog's `aws-vpc-module`. Subnets must span at least two
    Availability Zones.
  EOT
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "subnet_ids must contain at least two subnets across different Availability Zones."
  }
}

variable "endpoint_private_access" {
  description = "Whether the EKS cluster API server endpoint is reachable from within the VPC (private access)."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = <<-EOT
    Whether the EKS cluster API server endpoint is reachable from the public internet.

    Defaults to true for convenience (kubectl works out of the box without VPN/bastion
    access). Leaving public access enabled widens the attack surface of the cluster's
    control plane API: anyone on the internet can reach the endpoint (though they still
    need valid IAM/Kubernetes RBAC credentials to do anything). Production clusters
    often set this to false and rely on endpoint_private_access plus VPN, bastion, or
    Direct Connect/Transit Gateway access instead. If you disable public access, you
    need network connectivity into the VPC (or use public_access_cidrs, not exposed by
    this module) to reach the API server at all, including from CI/CD runners.
  EOT
  type        = bool
  default     = true
}

variable "authentication_mode" {
  description = <<-EOT
    EKS cluster authentication mode. One of:
    - "API": cluster access is managed entirely via EKS Access Entries (the current
      AWS-recommended approach; the legacy aws-auth ConfigMap is not used at all).
    - "API_AND_CONFIG_MAP": both Access Entries and the aws-auth ConfigMap are honored;
      useful only as a transitional state while migrating existing aws-auth entries.
    - "CONFIG_MAP": legacy mode, access managed solely via the aws-auth ConfigMap.

    Defaults to "API". Note that AWS does not allow moving back to a mode that drops
    Access Entries once enabled.
  EOT
  type        = string
  default     = "API"

  validation {
    condition     = contains(["API", "API_AND_CONFIG_MAP", "CONFIG_MAP"], var.authentication_mode)
    error_message = "authentication_mode must be one of \"API\", \"API_AND_CONFIG_MAP\", or \"CONFIG_MAP\"."
  }
}

variable "node_groups" {
  description = <<-EOT
    Map of EKS managed node groups to create, keyed by node group name.

    Each object supports:
    - `instance_types` (optional) List of EC2 instance types for the node group. Defaults to `["t3.medium"]`.
    - `desired_size`   (required) Desired number of worker nodes.
    - `min_size`       (required) Minimum number of worker nodes.
    - `max_size`       (required) Maximum number of worker nodes.
    - `ami_type`       (optional) EKS-optimized AMI type. Defaults to `"AL2023_x86_64_STANDARD"` (the current AWS default for new managed node groups on Kubernetes 1.30+).

    All node groups are created in `var.subnet_ids` and use the single node-group IAM
    role this module creates (see `node_group_iam_role_arn` output).
  EOT
  type = map(object({
    instance_types = optional(list(string), ["t3.medium"])
    desired_size   = number
    min_size       = number
    max_size       = number
    ami_type       = optional(string, "AL2023_x86_64_STANDARD")
  }))

  validation {
    condition     = length(var.node_groups) > 0
    error_message = "At least one node group must be defined."
  }
}

variable "tags" {
  description = "Tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}
