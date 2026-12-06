# AWS EC2 Terraform Module

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-623CE4?logo=terraform\&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-EC2-FF9900?logo=amazonaws\&logoColor=white)](https://aws.amazon.com/ec2/)
[![Release](https://img.shields.io/github/v/release/CHERUKURIPRAVEEN/aws-ec2-module)](https://github.com/CHERUKURIPRAVEEN/aws-ec2-module/releases)
[![License](https://img.shields.io/github/license/CHERUKURIPRAVEEN/aws-ec2-module)](https://github.com/CHERUKURIPRAVEEN/aws-ec2-module)

A reusable, secure, and production-oriented Terraform module for provisioning **AWS EC2 instances** with standardized networking, IAM, storage, monitoring, tagging, validation, security scanning, and CI/CD integration.

---

## 🚀 Features

* ✅ Create one or multiple EC2 instances
* ✅ Automatic Ubuntu AMI discovery
* ✅ Explicit AMI ID override
* ✅ VPC discovery using `Name` tag
* ✅ Public or private subnet selection
* ✅ Availability Zone-aware subnet selection
* ✅ IAM instance profile support
* ✅ Default SSM IAM role support
* ✅ Security group support
* ✅ Key pair support
* ✅ IMDSv2 enforced
* ✅ EBS optimization
* ✅ Encrypted GP3 root volume
* ✅ Configurable root volume size
* ✅ Detailed CloudWatch monitoring
* ✅ User-data template support
* ✅ Standardized mandatory tagging
* ✅ Custom tag support
* ✅ Terraform variable validation
* ✅ Terraform resource preconditions
* ✅ Terraform integration testing
* ✅ TFLint validation
* ✅ Checkov security scanning
* ✅ Automated release versioning

---

# ⚡ Quick Start

### Terraform Module

```hcl
module "ec2" {
  source = "git::https://github.com/CHERUKURIPRAVEEN/aws-ec2-module.git?ref=v0.18.0"

  region            = "us-east-1"
  availability_zone = "us-east-1a"

  application      = "myapp"
  application_code = "APP"

  environment      = "Dev"
  environment_code = "A1"

  project     = "my-project"
  owner       = "user@veen.com"
  app_owner   = "app@veen.com"
  description = "Development EC2 instance"

  backup = "NonProd"

  required_vpc_name            = "DEV_VPC"
  required_private_subnet_name = "APP"

  instance_type       = "t3.micro"
  number_of_instances = 1

  security_groups = [
    "sg-0123456789abcdef0"
  ]

  key_pair     = "MANAGED_KEY"
  instance_role = "V-EC2-SSM"

  os_disk_size       = 30
  ebs_optimized      = true
  detailed_monitoring = true
}
```

Then:

```bash
terraform init
terraform plan
terraform apply
```

---

# 🏗️ Architecture

```text
                         Terraform
                            │
                            ▼
                 ┌─────────────────────┐
                 │   AWS EC2 Module    │
                 └──────────┬──────────┘
                            │
          ┌─────────────────┼─────────────────┐
          │                 │                 │
          ▼                 ▼                 ▼
     ┌─────────┐      ┌───────────┐     ┌─────────┐
     │   VPC   │      │  Subnet   │     │   AMI   │
     │Discovery│      │ Selection │     │Discovery│
     └────┬────┘      └─────┬─────┘     └────┬────┘
          │                 │                │
          └─────────────────┼────────────────┘
                            ▼
                 ┌─────────────────────┐
                 │    EC2 Instance     │
                 │                     │
                 │  • IAM Role        │
                 │  • Security Groups │
                 │  • IMDSv2          │
                 │  • EBS Optimized    │
                 │  • Monitoring      │
                 │  • User Data       │
                 └──────────┬──────────┘
                            │
                            ▼
                 ┌─────────────────────┐
                 │   Encrypted GP3     │
                 │     Root Disk       │
                 └─────────────────────┘
```

---

# 🔐 Security by Default

The module is designed with security-oriented defaults.

| Security Control     | Configuration              |
| -------------------- | -------------------------- |
| Instance Metadata    | IMDSv2 required            |
| EBS Encryption       | Enabled                    |
| EBS Volume           | GP3                        |
| EBS Optimization     | Enabled                    |
| Detailed Monitoring  | Enabled                    |
| IAM Instance Profile | Supported                  |
| Public IP            | Not assigned by the module |
| AWS Credentials      | No hard-coded credentials  |
| Terraform Security   | Checkov                    |
| Terraform Linting    | TFLint                     |

The current implementation has been validated with Checkov security scanning.

---

# 🖥️ EC2 Configuration

## Instance Type

```hcl
instance_type = "t3.micro"
```

The instance type can be changed based on workload requirements.

---

## Multiple Instances

The module supports multiple EC2 instances:

```hcl
number_of_instances = 3
```

For example:

```text
DEV-A1-APP-01
DEV-A1-APP-02
DEV-A1-APP-03
```

This allows the same module configuration to provision multiple instances consistently.

---

# 🐧 AMI Configuration

The module supports both automatic AMI discovery and explicit AMI selection.

## Automatic AMI Discovery

When `ami_id` is not supplied, the module can discover an appropriate Ubuntu AMI.

```hcl
ami_id    = null
ami_name  = "ubuntu"
ami_owner = "099720109477"
```

This allows the module to use the latest matching AMI.

---

## Explicit AMI

For environments where the AMI must be controlled explicitly:

```hcl
ami_id = "ami-0123456789abcdef0"
```

This is recommended when organizations maintain a tested/golden AMI.

---

# 🌐 Networking

The module discovers the target VPC using the VPC `Name` tag.

```hcl
required_vpc_name = "DEV_VPC"
```

The module supports both private and public subnet selection.

---

## Private Subnet

```hcl
required_private_subnet_name = "APP"
required_public_subnet_name  = ""
```

---

## Public Subnet

```hcl
required_public_subnet_name  = "APP"
required_private_subnet_name = ""
```

---

## Subnet Selection

Subnet selection takes into account:

```text
VPC
 +
Subnet Name
 +
Availability Zone
```

Example:

```hcl
availability_zone = "us-east-1a"
```

The module validates that the requested subnet exists for the selected Availability Zone.

---

## Important

Do not provide both:

```hcl
required_public_subnet_name
```

and:

```hcl
required_private_subnet_name
```

at the same time.

The module contains validation/preconditions to prevent invalid subnet configuration.

---

# 🔑 IAM

The module supports attaching an IAM instance profile to EC2.

```hcl
instance_role = "V-EC2-SSM"
```

If no instance role is supplied, the module uses its configured default role.

This allows EC2 instances to integrate with services such as AWS Systems Manager without embedding AWS credentials on the instance.

---

# 🛡️ Instance Metadata Service

IMDSv2 is required.

Conceptually, the configuration is:

```hcl
metadata_options {
  http_endpoint = "enabled"
  http_tokens   = "required"
}
```

This prevents applications from accessing EC2 metadata without the required session token.

---

# 💾 Storage

The module creates an encrypted GP3 root volume.

Example:

```hcl
os_disk_size = 30
```

Configuration:

```text
Volume Type          : GP3
Encryption           : Enabled
Delete on Termination: Enabled
```

Minimum root disk size:

```text
8 GiB
```

---

# 📊 Monitoring

Detailed EC2 monitoring is enabled by default.

```hcl
detailed_monitoring = true
```

EBS optimization is also enabled by default:

```hcl
ebs_optimized = true
```

These settings can be overridden when required.

---

# 🔒 Security Groups

Security groups can be passed as a list.

```hcl
security_groups = [
  "sg-0123456789abcdef0",
  "sg-0123456789abcdef1"
]
```

The module does not create application-specific security-group rules itself; consumers provide the security groups appropriate for their workload.

---

# 🔐 Key Pair

Configure the EC2 key pair using:

```hcl
key_pair = "MANAGED_KEY"
```

---

# 📜 User Data

The module supports reusable user-data templates.

Example:

```hcl
user_data_template_name = "userdata"
```

The module loads the corresponding script from the repository's user-data directory.

Example:

```text
scripts/
└── userdata/
    └── userdata.sh
```

This allows initialization logic to be maintained separately from the main Terraform resource definition.

---

# 🏷️ Tagging

Tagging is an important part of the module design.

## Mandatory Tags

The module applies standardized metadata such as:

```text
application
application_code
environment
environment_code
project
backup
owner
app_owner
description
```

---

## Custom Tags

Additional tags can be supplied:

```hcl
tags = {
  team        = "platform"
  cost_center = "1234"
}
```

This allows consumers to add workload-specific metadata while retaining the required organizational tags.

---

# 📋 Example Configuration

```hcl
region            = "us-east-1"
availability_zone = "us-east-1a"

application      = "myapp"
application_code = "APP"

environment      = "Dev"
environment_code = "A1"

project     = "my-project"
owner       = "user@veen.com"
app_owner   = "app@veen.com"
description = "Development application server"

backup = "NonProd"

required_vpc_name            = "DEV_VPC"
required_private_subnet_name = "APP"

instance_type       = "t3.micro"
number_of_instances = 1

security_groups = [
  "sg-0123456789abcdef0"
]

key_pair      = "MANAGED_KEY"
instance_role = "V-EC2-SSM"

os_disk_size        = 30
ebs_optimized       = true
detailed_monitoring = true

tags = {
  team        = "platform"
  cost_center = "1234"
}
```

---

# 📤 Outputs

The module exposes EC2 information for downstream Terraform configurations.

| Output           | Description          |
| ---------------- | -------------------- |
| `instance_ids`   | EC2 instance IDs     |
| `instance_arns`  | EC2 instance ARNs    |
| `instance_names` | EC2 instance names   |
| `private_ips`    | Private IP addresses |
| `public_ips`     | Public IP addresses  |
| `private_dns`    | Private DNS names    |
| `public_dns`     | Public DNS names     |

Example:

```hcl
output "ec2_instance_ids" {
  value = module.ec2.instance_ids
}
```

---

# 🧪 Validation & Testing

The module uses multiple validation layers.

## Terraform Format

```bash
terraform fmt -check -recursive
```

## Terraform Validation

```bash
terraform validate
```

## TFLint

```bash
tflint --init
tflint --recursive
```

## Checkov

```bash
checkov \
  -d . \
  --framework terraform \
  --skip-path aws/dist
```

## Integration Test

The repository uses the existing Terraform configuration with:

```text
variables/test.tfvars
```

The integration test performs:

```text
Terraform Init
      ↓
Terraform Validate
      ↓
TFLint
      ↓
Checkov
      ↓
Terraform Plan
      ↓
Terraform Apply
      ↓
Terraform Destroy
```

This verifies that the module can successfully provision and destroy real AWS resources.

---

# 🔄 CI/CD Pipeline

The GitHub Actions pipeline runs on pushes to the `master` branch.

Pipeline:

```text
                    Push
                      │
                      ▼
             Checkout Repository
                      │
                      ▼
                 AWS CLI Setup
                      │
                      ▼
             Verify AWS Identity
                      │
                      ▼
              Terraform Setup
                      │
          ┌───────────┼───────────┐
          ▼           ▼           ▼
       Format      Validate     TFLint
          │           │           │
          └───────────┼───────────┘
                      ▼
                  Checkov
                      │
                      ▼
              Terraform Plan
                      │
                      ▼
              Terraform Apply
                      │
                      ▼
             Terraform Destroy
                      │
                      ▼
                Release Tag
```

---

# 🛡️ GitHub Actions Security

The pipeline also undergoes GitHub Actions security scanning.

Current validation includes controls covering:

* Shell injection
* Suspicious use of `curl`
* Suspicious network commands
* Unsafe GitHub Actions environment variables
* Workflow permissions

The workflow uses:

```yaml
permissions:
  contents: read
```

This follows the principle of granting the workflow only the permissions it requires.

---

# 🔑 CI/CD Authentication

The current integration pipeline uses AWS credentials supplied through GitHub secrets.

For production environments, a recommended future improvement is GitHub Actions OIDC:

```text
GitHub Actions
      │
      ▼
GitHub OIDC
      │
      ▼
AWS IAM Role
      │
      ▼
Temporary AWS Credentials
```

This avoids storing long-lived AWS access keys in GitHub.

---

# 🏷️ Release Management

The module uses Git tags for versioning.

Example:

```text
v0.18.0
   ↓
v0.19.0
   ↓
v0.20.0
   ↓
v0.21.0
```

The repository contains an automated release script:

```text
scripts/tag_increment.sh
```

The release process:

1. Fetches the latest Git tags
2. Determines the current version
3. Calculates the next version
4. Creates the Git tag
5. Pushes the tag to GitHub

Consumers can then pin the module to a specific release:

```hcl
module "ec2" {
  source = "git::https://github.com/CHERUKURIPRAVEEN/aws-ec2-module.git?ref=v0.18.0"
}
```

Pinning a specific release is recommended for production deployments.

---

# 📁 Repository Structure

```text
aws-ec2-module/
│
├── .github/
│   ├── actions/
│   │   ├── aws_cli/
│   │   ├── checkov/
│   │   ├── terraform/
│   │   └── tflint/
│   │
│   └── workflows/
│       └── terraform-main.yml
│
├── scripts/
│   ├── tag_increment.sh
│   └── userdata/
│       └── userdata.sh
│
├── variables/
│   └── test.tfvars
│
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tf
├── README.md
└── .gitignore
```

---

# ⚙️ Requirements

| Requirement  | Version                          |
| ------------ | -------------------------------- |
| Terraform    | `>= 1.12.0`                      |
| AWS Provider | `~> 6.42`                        |
| AWS CLI      | Required for integration testing |
| TFLint       | Required by CI/CD                |
| Checkov      | Required by CI/CD                |

---

# 🌎 Supported Environments

The module currently validates the following environment values:

```text
Dev
Qa
Stage
PreProd
Production
```

Environment codes are also validated according to the module's current organizational conventions.

---

# 👤 Ownership

The current module validates the `owner` and `app_owner` values against the organization's email-domain convention.

Example:

```hcl
owner     = "user@veen.com"
app_owner = "app@veen.com"
```

This is intentional for the current organizational implementation.

If the module is later published as a fully generic public Terraform Registry module, this restriction can be made configurable.

---

# 🧭 Design Principles

The module follows these principles:

### Secure by Default

```text
IMDSv2              → Required
EBS Encryption      → Enabled
EBS Optimization    → Enabled
Detailed Monitoring → Enabled
```

### Validate Before Deployment

Terraform validation and preconditions catch invalid configuration before infrastructure is created.

### Standardized Infrastructure

Networking, naming, tagging, IAM, and storage follow consistent conventions.

### Reusable

The same module can provision one or multiple EC2 instances.

### Test Before Release

Every release is validated through:

```text
Terraform
   +
TFLint
   +
Checkov
   +
Integration Test
```

### Versioned Releases

Consumers can pin an exact module version instead of relying on the latest source.

---

# 🛠️ Terraform Commands

Initialize:

```bash
terraform init
```

Format:

```bash
terraform fmt -recursive
```

Validate:

```bash
terraform validate
```

Plan:

```bash
terraform plan -var-file=variables/test.tfvars
```

Apply:

```bash
terraform apply -var-file=variables/test.tfvars
```

Destroy:

```bash
terraform destroy -var-file=variables/test.tfvars
```

---

# 📌 Production Recommendations

Before using the module for critical production workloads:

* Pin the module to a specific release.
* Use a tested/golden AMI for production.
* Prefer private subnets for workloads that do not require direct internet exposure.
* Use least-privilege IAM roles.
* Use GitHub OIDC instead of long-lived AWS credentials where possible.
* Review security-group rules independently.
* Use customer-managed KMS keys where organizational requirements demand them.
* Maintain separate Terraform state for each environment.
* Run the complete CI/CD validation before releasing a new module version.

---

# 🗺️ Future Enhancements

Potential improvements for future releases include:

* GitHub Actions OIDC authentication
* Optional customer-managed KMS key support
* Additional EBS volumes
* Elastic IP support
* Termination protection
* Additional AMI/OS support
* More flexible organizational validation
* Terraform Registry publication
* Automated release notes
* Terraform native tests
* Multi-region integration testing

---

# 📦 Current Release

**Version:** `v0.21.0`

The module is currently integration-tested through the repository's GitHub Actions pipeline.

---

# 👨‍💻 Maintainer

**Praveen Cherukuri**

GitHub:

https://github.com/CHERUKURIPRAVEEN/aws-ec2-module

---

## License

Add the appropriate organizational license to this repository.
