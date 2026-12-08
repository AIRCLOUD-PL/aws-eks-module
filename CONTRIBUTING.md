# Contributing to aws-eks-module

## 🤝 Welcome Contributors!

Thank you for your interest in contributing to our enterprise-grade AWS Terraform modules! This guide will help you get started.

## 📋 Prerequisites

- **Terraform**: >= 1.5.0
- **AWS CLI**: Latest version, with configured credentials/profile
- **Git**: Latest version
- **Valid AWS account** with appropriate EKS/IAM/EC2 permissions

## 🏗️ Development Environment Setup

### 1. Clone the Repository
```bash
git clone https://github.com/AIRCLOUD-PL/aws-eks-module.git
cd aws-eks-module
```

### 2. Set Up AWS Credentials
```bash
# Method 1: AWS CLI profile
aws configure --profile your-profile
export AWS_PROFILE="your-profile"

# Method 2: Environment Variables
export AWS_ACCESS_KEY_ID="your-access-key-id"
export AWS_SECRET_ACCESS_KEY="your-secret-access-key"
export AWS_REGION="eu-west-1"
```

### 3. Validate Terraform
```bash
terraform init -backend=false
terraform validate
```

## 📝 Contribution Workflow

### 1. Create Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes
- Follow our coding standards
- Update documentation and examples
- Keep `main.tf`/`variables.tf`/`outputs.tf` in sync with `terraform-docs`

### 3. Run Checks Locally
```bash
terraform fmt -recursive .
terraform init -backend=false
terraform validate

# Also validate both examples
cd examples/basic-eks && terraform init -backend=false && terraform validate && cd ../..
cd examples/complete-eks && terraform init -backend=false && terraform validate && cd ../..

terraform-docs markdown table --config .terraform-docs.yml .
```

### 4. Submit Pull Request
- Fill out PR template completely
- Ensure all checks pass
- Request review from appropriate team

## 🎯 Types of Contributions

### 🐛 Bug Fixes
- Fix security vulnerabilities
- Resolve Terraform validation issues
- Improve module reliability

### ✨ New Features
- Add new node group or access configuration patterns
- Enhance existing module inputs/outputs
- Improve security compliance

### 📚 Documentation
- Update README files
- Improve code comments
- Add usage examples

## 📐 Coding Standards

### Terraform Code
```hcl
# Use descriptive resource names
resource "aws_eks_node_group" "this" {
  for_each = var.node_groups

  cluster_name    = aws_eks_cluster.this.name
  node_group_name = each.key
  node_role_arn   = aws_iam_role.node_group.arn
  subnet_ids      = var.subnet_ids

  scaling_config {
    desired_size = each.value.desired_size
    min_size     = each.value.min_size
    max_size     = each.value.max_size
  }
}
```

## 🔒 Security Guidelines

### Security Requirements
- ✅ Never make the caller pre-create or pass in cluster/node-group IAM role ARNs — this module owns that complexity
- ✅ Keep the cluster IAM role and node-group IAM role separate, each with only the managed policies it needs
- ✅ New inputs must keep the endpoint-access and authentication-mode tradeoffs explicit, not silently changed
- ✅ Follow the AWS Well-Architected security pillar

### Security Testing
- All changes must pass `terraform validate` on the root module and both examples
- Regular vulnerability scanning required
- Security audit before major releases

## 📊 Module Structure

This module follows this structure:
```
aws-eks-module/
├── main.tf              # IAM roles, EKS cluster, managed node groups
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── versions.tf          # Provider versions
├── README.md            # Module documentation
├── SECURITY.md          # Security considerations
├── examples/
│   ├── basic-eks/        # Minimal cluster, single node group
│   └── complete-eks/     # Multiple node groups, explicit version, tags
└── .github/workflows/    # CI/CD pipeline
```

## 📋 Pull Request Checklist

Before submitting your PR, ensure:

- [ ] **Code Quality**
  - [ ] Terraform code validates successfully (root + both examples)
  - [ ] `terraform fmt -recursive .` produces no diff
  - [ ] Code follows style guidelines

- [ ] **Documentation**
  - [ ] README updated (if applicable)
  - [ ] Code comments added
  - [ ] Examples provided

- [ ] **Security**
  - [ ] Security review completed
  - [ ] No secrets in code
  - [ ] Compliance requirements met

## 📞 Getting Help

### Communication Channels
- **GitHub Issues**: Bug reports and feature requests
- **GitHub Discussions**: General questions and ideas
- **Email**: aws-modules@aircloud.pl

### Code Review Process
1. **Automated Checks**: CI/CD pipeline runs automatically
2. **Peer Review**: At least 2 approvals required
3. **Security Review**: Security team review for sensitive changes
4. **Maintainer Approval**: Final approval from module maintainers

## 📄 License

By contributing, you agree that your contributions will be licensed under the same license as this project.

---

For questions or assistance, don't hesitate to reach out to our maintainers or open an issue.
