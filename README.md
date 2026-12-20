# Project Bedrock

**AWS Infrastructure Automation and Kubernetes Microservices Deployment**

Project Bedrock is an Infrastructure-as-Code and CI/CD project that provisions a production-style AWS environment and deploys the Google Online Boutique microservices application to Amazon EKS.

The project uses Terraform to provision cloud infrastructure, Docker to package application services, Amazon ECR to store container images, Kubernetes to orchestrate workloads, and GitHub Actions to automate infrastructure and application deployment.

## Architecture

<p align="center">
  <img src="architecture.png" alt="Architecture View" width="500" />
</p>

## Prerequisites

The following tools and accounts were used
- Git, Docker components, Terraform 1.11 or later, AWS account with appropraite permissions, AWS CLI v2, kubectl, Helm 3 and jq

## Rehearsal on the AWS Emulator

## Rehearsal on the AWS Emulator

Before provisioning real AWS infrastructure, the Terraform config is rehearsed against a local AWS emulator.

The emulator configuration uses:

- `terraform/emulator.tfvars`
- `terraform/emulator_override.tf`
- Local Terraform state.
- Emulator-specific credentials and endpoint configuration.

emulator override must not be committed to the repository.

### 1. Start the AWS emulator

Start the configured emulator container and verify that it is running:

```bash
docker ps
```

### 2. Configure emulator credentials

Set the emulator environment variables according to the configured endpoint and local credentials:

```bash
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE

export AWS_ENDPOINT_URL="https://127.0.0.1:9297"
export AWS_SHARED_CREDENTIALS_FILE=~/.aws/emulator/9297/emulator_credentials
export AWS_CONFIG_FILE=~/.aws/emulator/9297/config
export AWS_CA_BUNDLE=~/.aws/emulator/9297/ca.pem

export AWS_REGION=us-east-1
export AWS_EC2_METADATA_DISABLED=true
export AWS_DISABLE_HOST_PREFIX_INJECTION=true
```

### 3. Initialise Terraform

```bash
cd terraform

terraform init -backend=false
terraform validate
```

### 4. Plan and apply

```bash
terraform plan \
  -var-file=emulator.tfvars \
  -out=emulator.tfplan

terraform apply emulator.tfplan
```

### 5. Verify idempotency

Run a second plan:

```bash
terraform plan \
  -var-file=emulator.tfvars \
  -no-color
```

The expected result is:

```text
No changes. Your infrastructure matches the configuration.
```

### 6. Rehearsal evidence

The following evidence files are maintained in the repository:

```text
evidence/
├── emulator-apply.txt
└── emulator-replan.txt
```

These record the successful emulator apply and the subsequent no-change plan.

## Deploy

The production infrastructure is provisioned on AWS using Terraform and an encrypted S3 remote backend.

### 1. Authenticate with AWS

```bash
aws sso login --profile devops
aws sts get-caller-identity --profile devops
```

### 2. Configure production environment

Remove emulator-specific environment overrides before connecting to real AWS:

```bash
unset AWS_ENDPOINT_URL
unset AWS_ACCESS_KEY_ID
unset AWS_SECRET_ACCESS_KEY
unset AWS_SESSION_TOKEN
unset AWS_SHARED_CREDENTIALS_FILE
unset AWS_CONFIG_FILE
unset AWS_CA_BUNDLE
unset AWS_DISABLE_HOST_PREFIX_INJECTION
unset AWS_EC2_METADATA_DISABLED
```

Set the production profile:

```bash
export AWS_PROFILE=devops
export AWS_REGION=us-east-1
export AWS_DEFAULT_REGION=us-east-1

export TF_VAR_use_emulator=false
export TF_VAR_aws_region=us-east-1
```

Ensure the emulator override file is absent:

```bash
rm -f emulator_override.tf
```

### 3. Initialise the production backend

```bash
terraform init -reconfigure
```

The production Terraform state is stored remotely in the configured S3 backend.

### 4. Review and apply infrastructure

```bash
terraform fmt -check -recursive
terraform validate
terraform plan -out=production.tfplan
```

Review the proposed changes before applying:

```bash
terraform apply production.tfplan
```

### 5. Configure Kubernetes access

```bash
aws eks update-kubeconfig \
  --name project-bedrock-cluster \
  --region us-east-1 \
  --profile devops
```

Verify the cluster:

```bash
kubectl get nodes
```

### 6. Deploy the application

The application deployment is automated through GitHub Actions. The workflow builds and pushes all 11 microservice images to Amazon ECR, retrieves Redis connection configuration from AWS Secrets Manager, deploys the application using Helm, applies the Kubernetes ingress and verifies application health through the ALB.

## Pipeline

Project Bedrock uses GitHub Actions for infrastructure automation and application CI/CD.

### Infrastructure pipeline

The `terraform.yml` workflow automates Terraform validation, planning and application.

The workflow uses:

- Terraform for infrastructure management.
- AWS OIDC for GitHub Actions authentication.
- S3 for remote Terraform state.
- GitHub pull request comments for Terraform plan visibility.
- The `production` GitHub Environment for production approval and deployment controls.

### Application CI/CD pipeline

The `deploy.yml` workflow automates application deployment.

The pipeline follows these stages:

1. **Prepare:** Authenticate with AWS and retrieve Terraform outputs.
2. **Build:** Build all 11 microservice container images.
3. **Push:** Publish images to Amazon ECR using the Git commit SHA as the image tag.
4. **Deploy:** Configure Kubernetes access and deploy the application using Helm.
5. **Ingress:** Apply the Kubernetes ingress resource.
6. **Verify:** Check the application health endpoint through the Application Load Balancer.

Both workflows authenticate with AWS through GitHub OIDC rather than storing static AWS access keys in GitHub repository secrets.

## Teardown

The teardown process follows this order:

### 1. Remove the Kubernetes ingress

```bash
kubectl delete -f k8s/ingress.yaml
```

Wait for the Application Load Balancer to be deleted.

### 2. Uninstall Helm releases

```bash
helm uninstall kps -n monitoring
helm uninstall onlineboutique -n online-boutique
helm uninstall aws-load-balancer-controller -n kube-system
```

### 3. Destroy Terraform-managed infrastructure

From the Terraform directory:

```bash
terraform plan -destroy
terraform destroy
```

Review the destruction plan before confirming.
