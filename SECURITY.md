# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

If you discover a security vulnerability in this Terraform module, please report it to our security team.

### How to Report

1. **Do not create a public GitHub issue** for security vulnerabilities
2. Email security@aircloud.pl with details
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Response Timeline

- **Initial Response**: Within 24 hours
- **Vulnerability Assessment**: Within 72 hours
- **Fix Development**: Within 1-2 weeks for critical issues
- **Public Disclosure**: After fix is deployed

## Security Best Practices

This module implements several security best practices:

- **IAM Role Separation**: The cluster IAM role (trusted by `eks.amazonaws.com`, `AmazonEKSClusterPolicy`) and the node-group IAM role (trusted by `ec2.amazonaws.com`, `AmazonEKSWorkerNodePolicy` + `AmazonEKS_CNI_Policy` + `AmazonEC2ContainerRegistryReadOnly`) are distinct roles with no shared trust policy or permissions
- **Access Entries by Default**: `authentication_mode` defaults to `"API"`, so cluster access is managed through EKS Access Entries rather than the legacy, harder-to-audit aws-auth ConfigMap
- **Explicit Endpoint Access Tradeoff**: Both `endpoint_private_access` and `endpoint_public_access` default to `true` for convenience; production clusters should evaluate disabling `endpoint_public_access` to shrink the control plane's attack surface (see README)
- **Sensitive CA Data**: `cluster_certificate_authority_data` is marked `sensitive` in the outputs, even though downstream kubectl/Kubernetes providers need it
- **No VPC Creation**: This module never creates or modifies networking — it consumes `subnet_ids` from an existing, caller-managed VPC, keeping network security boundaries under the caller's explicit control

## Security Scanning

We use automated tools to scan for vulnerabilities:

- **Checkov**: Infrastructure as Code security scanning
- **TFLint**: Terraform linting and best practices
- **Trivy**: Container and IaC vulnerability scanning

## Contact

For security-related questions: security@aircloud.pl
