# AWS EC2 Terraform Module

Reusable module for provisioning one or more EC2 instances in an existing VPC and selected subnet.

[Source repository](https://github.com/CHERUKURIPRAVEEN/aws-ec2-module) · [Version tags](https://github.com/CHERUKURIPRAVEEN/aws-ec2-module/tags)

## Features

- Direct AMI ID or most-recent HVM AMI lookup by name pattern and owner.
- VPC discovery by Name tag and subnet discovery by name pattern and availability zone.
- Required IMDSv2, encrypted gp3 root volume, configurable detailed monitoring and EBS optimization.
- Existing IAM instance profile, security groups and key pair; custom or template-based user data.
- Sequential instance names and organizational tags.

## Requirements

| Dependency | Version |
| --- | --- |
| Terraform | `>= 1.12.0` |
| hashicorp/aws | `~> 6.42` |

Configure AWS authentication in the calling environment using an authorized role or AWS IAM Identity Center profile. Keep credentials out of Terraform files. The example uses `master` to match the documented source; pin a tested Git tag or commit for production.

## Usage

```hcl
provider "aws" {
  region = "us-east-1"
}

module "ec2" {
  source = "git::https://github.com/CHERUKURIPRAVEEN/aws-ec2-module.git?ref=master"

  application      = "KUBE"
  application_code = "K8S"
  environment      = "Dev"
  environment_code = "A1"
  project          = "K8S"
  owner            = "infra@veen.com"
  app_owner        = "apps@veen.com"
  description      = "Kubernetes development infrastructure"
  region           = "us-east-1"
  tags             = { env = "NP" }
  ami_name                     = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
  ami_owner                    = "099720109477"
  required_vpc_name            = "DEV-K8S-VPC"
  required_private_subnet_name = "private"
  availability_zone            = "us-east-1a"
  instance_type                = "t3.micro"
  instance_role                = "V-EC2-SSM"
  key_pair                     = null
  security_groups              = ["sg-0123456789abcdef0"] # Replace with an existing SG ID
  number_of_instances          = 1
  os_disk_size                 = 30
  backup                       = "N/A"
  user_data                    = "#!/bin/bash\n"
}
```

All example values are illustrative; replace them with values appropriate to your AWS account.

## Common inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `region` | `string` | `us-east-1` | AWS region input; keep the caller provider in the same region. |
| `application` | `string` | Required | Application label, maximum 7 characters. |
| `application_code` | `string` | Required | Application identifier, maximum 3 characters. |
| `environment` | `string` | `Dev` | Dev, Qa, Stage, PreProd or Production. |
| `environment_code` | `string` | `A1` | Exactly two characters. |
| `project` | `string` | `""` | Project label, maximum 7 characters. |
| `owner` | `string` | Required | Owner email in the `@veen.com` domain. |
| `app_owner` | `string` | Required | Application owner email in the `@veen.com` domain. |
| `description` | `string` | Required | Purpose of the resources. Minimum 10 characters. |
| `tags` | `map(string)` | `{ env = "NP" }` | Additional tags; mandatory tags take precedence. |

## Module-specific inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `ami_name` | `string` | `ubuntu` | AMI name filter; use an actual matching pattern when discovering AMIs. |
| `ami_id` | `string` | `null` | Explicit AMI ID; bypasses lookup. |
| `ami_owner` | `string` | `null` | 12-digit owner account, required for lookup. |
| `backup` | `string` | `N/A` | Tag only: N/A, NonProd or Prod. |
| `availability_zone` | `string` | `us-east-1a` | Target subnet AZ. |
| `required_vpc_name` | `string` | `MANAGEMENT_VPC` | Existing VPC Name tag. |
| `instance_type` | `string` | `t3.micro` | EC2 instance type. |
| `instance_role` | `string` | `null` | Existing instance profile name; falls back to V-EC2-SSM. |
| `security_groups` | `list(string)` | `[]` | Existing security group IDs. |
| `key_pair` | `string` | `MANAGED_KEY` | Existing key pair name; null omits it. |
| `number_of_instances` | `number` | `1` | Instance count, 1–99; supply an integer. |
| `user_data` | `string` | `null` | Custom bootstrap content. |
| `user_data_template_name` | `string` | `userdata` | Template basename in scripts/userdata. |
| `os_disk_size` | `number` | `30` | Root volume GiB, minimum 8. |
| `required_public_subnet_name` | `string` | `""` | Public subnet name token. |
| `required_private_subnet_name` | `string` | `""` | Private subnet name token. |
| `detailed_monitoring` | `bool` | `true` | One-minute EC2 monitoring. |
| `ebs_optimized` | `bool` | `true` | EBS optimization. |

## Outputs

| Name | Description |
| --- | --- |
| `instance_ids` | Instance IDs |
| `instance_arns` | Instance ARNs |
| `instance_names` | Instance Name tags |
| `private_ips` | Private IPv4 addresses |
| `public_ips` | Public IPv4 addresses, when assigned |
| `private_dns` | Private DNS names |
| `public_dns` | Public DNS names, when assigned |

## Resources managed

- `aws_instance.this` (one per count; root EBS device configured inline).
- Read-only AMI, VPC and subnet data sources.

## Configuration and operational notes

Provide exactly one of the public/private subnet tokens. The module searches for an uppercase Name pattern `<VPC-ID>-SUBNET-<TOKEN>-*` and selects a subnet in the requested AZ. If several match, the first is selected. For the companion VPC module, use `private` or `public` as the token.

Instance names follow `ENVIRONMENT-ENVIRONMENT_CODE-APPLICATION_CODE-NN` (for example `DEV-A1-K8S-01`). The root disk is deleted on termination. The backup tag does not create backup policies. The module does not explicitly override public-IP assignment, so review subnet settings. It does not create IAM profiles, key pairs or security groups; the supplied resources must already exist. Use a tested AMI compatible with the instance type and prefer private subnets. The example overrides user data with a minimal script; use your own bootstrap or the existing template as needed.

## Tagging convention

Mandatory tags: `application`, `application_code`, `environment`, `environment_code`, `project`, `owner`, `app_owner`, `description`, `backup`. For resources using the common tag merge, custom tags are applied first, mandatory tags next, and the generated `Name` last.  Set the `env` custom tag explicitly for production; it is not derived automatically from `environment`.

## Validation and deployment

Run from the calling root module directory with valid AWS credentials:

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Optional static checks (install and configure the tools first):

```bash
tflint --init
tflint --recursive
checkov -d .
```

Review all changes before applying. Keep state protected and separated by environment. Test upgrades in non-production before promoting a version. These commands are guidance, not a claim that the example has been deployed or passed scans.

## Maintainer

Praveen Cherukuri · [GitHub](https://github.com/CHERUKURIPRAVEEN)
