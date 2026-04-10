# Atlas VPC Lab

`Atlas VPC Lab` is a beginner-friendly AWS Terraform project that provisions a simple VPC environment with a public subnet, internet gateway, route table, security group, Elastic IP, and an Ubuntu EC2 web server.

This project started as a hands-on way to learn how Terraform works in the real world. Instead of only reading about infrastructure as code, I used this setup to understand how individual AWS resources connect together and how Terraform tracks those relationships through configuration, planning, and apply steps.

## What This Project Builds

- A custom AWS VPC
- An internet gateway for public internet access
- A public route table and subnet association
- A public subnet in `ap-south-1a`
- A security group allowing HTTP, HTTPS, and SSH
- An Ubuntu EC2 instance running Apache
- An Elastic IP for stable public access

## Why I Built It

I wanted a project that would help me move beyond Terraform syntax and actually understand infrastructure design. Building this VPC lab helped me learn:

- How to define AWS resources declaratively
- How Terraform handles dependencies between resources
- How networking components like VPCs, subnets, route tables, and gateways fit together
- How user data can bootstrap an EC2 instance automatically
- How to structure Terraform files so the project is easier to read and maintain

## Project Structure

```text
.
|-- main.tf
|-- outputs.tf
|-- versions.tf
|-- terraform.tfvars.example
|-- .gitignore
`-- README.md
```

## How To Use

1. Install Terraform and configure an AWS account.
2. Copy `terraform.tfvars.example` to `terraform.tfvars`.
3. Add your AWS credentials to the new `terraform.tfvars` file.
4. Initialize the project:

```bash
terraform init
```

5. Review the execution plan:

```bash
terraform plan
```

6. Apply the infrastructure:

```bash
terraform apply
```

## Example Variables File

```hcl
aws_access_key = "YOUR_AWS_ACCESS_KEY"
aws_secret_key = "YOUR_AWS_SECRET_KEY"
```

## Learning Reflection

The most valuable part of this project was seeing how one change in code can affect the full infrastructure plan. It made Terraform feel less like a collection of commands and more like a reliable way to model cloud infrastructure. Working through this VPC setup gave me better intuition for AWS networking and more confidence in reading and writing Terraform configurations.

## Security Note

The real `terraform.tfvars` file is intentionally ignored by git because it may contain secrets. If AWS access keys were stored locally during development, they should be rotated and replaced with a safer approach such as AWS profiles, environment variables, or IAM roles.

## Cleanup

To destroy the resources created by this project:

```bash
terraform destroy
```
