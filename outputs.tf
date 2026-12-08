output "cluster_id" {
  description = "ID of the EKS cluster."
  value       = aws_eks_cluster.this.id
}

output "cluster_endpoint" {
  description = "Endpoint URL of the EKS cluster's Kubernetes API server."
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for the cluster, required by kubectl/Kubernetes providers to connect. Marked sensitive as credential-adjacent material."
  value       = aws_eks_cluster.this.certificate_authority[0].data
  sensitive   = true
}

output "cluster_iam_role_arn" {
  description = "ARN of the IAM role created for the EKS cluster (trusted by eks.amazonaws.com)."
  value       = aws_iam_role.cluster.arn
}

output "node_group_iam_role_arn" {
  description = "ARN of the IAM role created for EKS managed node groups (trusted by ec2.amazonaws.com)."
  value       = aws_iam_role.node_group.arn
}

output "node_group_names" {
  description = "List of managed node group names created by this module."
  value       = [for ng in aws_eks_node_group.this : ng.node_group_name]
}
