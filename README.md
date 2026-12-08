<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# aws-eks-module

**AWS EKS cluster Terraform module — parameterised, aws 6.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/aws-eks-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/aws-eks-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/aws-eks-module?sort=semver)](https://github.com/AIRCLOUD-PL/aws-eks-module/releases)

This Terraform module creates a production-grade Amazon EKS cluster with one or more managed node groups, including the IAM roles EKS requires but does not create automatically.

## Features

- **Self-Contained IAM**: Creates both the cluster IAM role (`eks.amazonaws.com`, `AmazonEKSClusterPolicy`) and the node-group IAM role (`ec2.amazonaws.com`, `AmazonEKSWorkerNodePolicy` + `AmazonEKS_CNI_Policy` + `AmazonEC2ContainerRegistryReadOnly`) — callers never pre-create roles or pass in ARNs
- **Multiple Managed Node Groups**: Declare any number of node groups as a simple keyed map, each with its own instance types, scaling config, and AMI type
- **Access Entries by Default**: `authentication_mode` defaults to `"API"`, the current AWS-recommended cluster access model, instead of the legacy aws-auth ConfigMap
- **Explicit Endpoint Access**: `endpoint_private_access` and `endpoint_public_access` are both caller-controlled, with the security tradeoff documented below
- **No Hidden Networking**: This module never creates a VPC or subnets — it consumes `subnet_ids` from an existing network

## Usage

Pin the module to a release tag:

```hcl
module "eks" {
  source = "git::https://github.com/AIRCLOUD-PL/aws-eks-module.git?ref=v1.0.0"

  cluster_name = "my-cluster"
  subnet_ids   = module.vpc.private_subnet_ids # e.g. from aws-vpc-module

  node_groups = {
    default = {
      desired_size = 2
      min_size     = 1
      max_size     = 3
    }
  }
}
```

**`subnet_ids` must already exist** — this module does not create a VPC. A typical source is this catalog's own [`aws-vpc-module`](https://github.com/AIRCLOUD-PL/aws-vpc-module) (its `public_subnet_ids`/`private_subnet_ids` outputs), or any other existing VPC with subnets spanning at least two Availability Zones.

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

## Security Features

- **IAM Role Separation**: The cluster role and node-group role are distinct, each carrying only the managed policies it needs — no shared trust policy, no caller-supplied ARNs to get wrong
- **Access Entries by Default**: `authentication_mode = "API"` manages cluster access through EKS Access Entries rather than the harder-to-audit aws-auth ConfigMap; `bootstrap_cluster_creator_admin_permissions` is set so the creator retains admin access immediately after creation
- **Endpoint Access Tradeoff**: `endpoint_public_access` defaults to `true` for convenience (kubectl works without VPN/bastion access). This widens the control plane's attack surface — valid IAM/RBAC credentials are still required, but the endpoint itself is internet-reachable. Production clusters often set `endpoint_public_access = false` and rely on `endpoint_private_access` plus VPN, bastion, Direct Connect, or Transit Gateway connectivity instead
- **Sensitive CA Data**: `cluster_certificate_authority_data` is marked `sensitive` in the outputs, even though kubectl/Kubernetes providers need it downstream
- **Least Surface Area**: This module creates only the IAM roles, the EKS cluster, and managed node groups — no VPC, security groups, KMS keys, or logging configuration are created or modified

## Examples

See the [examples](./examples/) directory for complete usage examples:

- [Basic EKS](./examples/basic-eks/): minimal cluster, single managed node group, inline VPC/subnets
- [Complete EKS](./examples/complete-eks/): multiple node groups (general-purpose + larger-instance pool), both endpoint access modes enabled, explicit Kubernetes version, tags

## Contributing

Please read our [contributing guidelines](CONTRIBUTING.md) before submitting pull requests.

## License

This module is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_eks_cluster.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_cluster) | resource |
| [aws_eks_node_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_node_group) | resource |
| [aws_iam_role.cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.node_group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.cluster_AmazonEKSClusterPolicy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.node_AmazonEC2ContainerRegistryReadOnly](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.node_AmazonEKSWorkerNodePolicy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.node_AmazonEKS_CNI_Policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_policy_document.cluster_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.node_assume_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_authentication_mode"></a> [authentication\_mode](#input\_authentication\_mode) | EKS cluster authentication mode. One of:<br/>- "API": cluster access is managed entirely via EKS Access Entries (the current<br/>  AWS-recommended approach; the legacy aws-auth ConfigMap is not used at all).<br/>- "API\_AND\_CONFIG\_MAP": both Access Entries and the aws-auth ConfigMap are honored;<br/>  useful only as a transitional state while migrating existing aws-auth entries.<br/>- "CONFIG\_MAP": legacy mode, access managed solely via the aws-auth ConfigMap.<br/><br/>Defaults to "API". Note that AWS does not allow moving back to a mode that drops<br/>Access Entries once enabled. | `string` | `"API"` | no |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | Name of the EKS cluster. Used as the cluster name and as a prefix for the IAM roles this module creates. | `string` | n/a | yes |
| <a name="input_endpoint_private_access"></a> [endpoint\_private\_access](#input\_endpoint\_private\_access) | Whether the EKS cluster API server endpoint is reachable from within the VPC (private access). | `bool` | `true` | no |
| <a name="input_endpoint_public_access"></a> [endpoint\_public\_access](#input\_endpoint\_public\_access) | Whether the EKS cluster API server endpoint is reachable from the public internet.<br/><br/>Defaults to true for convenience (kubectl works out of the box without VPN/bastion<br/>access). Leaving public access enabled widens the attack surface of the cluster's<br/>control plane API: anyone on the internet can reach the endpoint (though they still<br/>need valid IAM/Kubernetes RBAC credentials to do anything). Production clusters<br/>often set this to false and rely on endpoint\_private\_access plus VPN, bastion, or<br/>Direct Connect/Transit Gateway access instead. If you disable public access, you<br/>need network connectivity into the VPC (or use public\_access\_cidrs, not exposed by<br/>this module) to reach the API server at all, including from CI/CD runners. | `bool` | `true` | no |
| <a name="input_kubernetes_version"></a> [kubernetes\_version](#input\_kubernetes\_version) | Kubernetes version for the EKS control plane (e.g. "1.34"). Defaults to a currently standard-supported EKS version; pin this explicitly in production to control upgrade timing. | `string` | `"1.34"` | no |
| <a name="input_node_groups"></a> [node\_groups](#input\_node\_groups) | Map of EKS managed node groups to create, keyed by node group name.<br/><br/>Each object supports:<br/>- `instance_types` (optional) List of EC2 instance types for the node group. Defaults to `["t3.medium"]`.<br/>- `desired_size`   (required) Desired number of worker nodes.<br/>- `min_size`       (required) Minimum number of worker nodes.<br/>- `max_size`       (required) Maximum number of worker nodes.<br/>- `ami_type`       (optional) EKS-optimized AMI type. Defaults to `"AL2023_x86_64_STANDARD"` (the current AWS default for new managed node groups on Kubernetes 1.30+).<br/><br/>All node groups are created in `var.subnet_ids` and use the single node-group IAM<br/>role this module creates (see `node_group_iam_role_arn` output). | <pre>map(object({<br/>    instance_types = optional(list(string), ["t3.medium"])<br/>    desired_size   = number<br/>    min_size       = number<br/>    max_size       = number<br/>    ami_type       = optional(string, "AL2023_x86_64_STANDARD")<br/>  }))</pre> | n/a | yes |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | List of subnet IDs for the EKS control plane (vpc\_config) and, by default, for<br/>every managed node group. This module does NOT create a VPC or subnets — it<br/>consumes subnet IDs from an existing network, e.g. the public/private subnet<br/>outputs of this catalog's `aws-vpc-module`. Subnets must span at least two<br/>Availability Zones. | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to all resources created by this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cluster_certificate_authority_data"></a> [cluster\_certificate\_authority\_data](#output\_cluster\_certificate\_authority\_data) | Base64-encoded certificate authority data for the cluster, required by kubectl/Kubernetes providers to connect. Marked sensitive as credential-adjacent material. |
| <a name="output_cluster_endpoint"></a> [cluster\_endpoint](#output\_cluster\_endpoint) | Endpoint URL of the EKS cluster's Kubernetes API server. |
| <a name="output_cluster_iam_role_arn"></a> [cluster\_iam\_role\_arn](#output\_cluster\_iam\_role\_arn) | ARN of the IAM role created for the EKS cluster (trusted by eks.amazonaws.com). |
| <a name="output_cluster_id"></a> [cluster\_id](#output\_cluster\_id) | ID of the EKS cluster. |
| <a name="output_node_group_iam_role_arn"></a> [node\_group\_iam\_role\_arn](#output\_node\_group\_iam\_role\_arn) | ARN of the IAM role created for EKS managed node groups (trusted by ec2.amazonaws.com). |
| <a name="output_node_group_names"></a> [node\_group\_names](#output\_node\_group\_names) | List of managed node group names created by this module. |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD Terraform module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with AWS landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
