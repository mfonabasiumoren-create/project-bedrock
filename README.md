# Project Bedrock — Online Boutique on Amazon EKS

## Architecture

Project Bedrock provisions the infrastructure required to deploy Google's Online Boutique microservices application on Amazon Elastic Kubernetes Service (Amazon EKS).

The intended production architecture includes:

- An Amazon VPC spanning two Availability Zones.
- Four subnets: two public and two private.
- An Internet Gateway and NAT Gateway for network connectivity.
- An Application Load Balancer (ALB) for public access to the application.
- An Amazon EKS cluster and managed node group running the application workloads.
- Amazon ECR repositories for the application container images.
- Amazon ElastiCache for Redis to support the cart service.
- AWS Secrets Manager for Redis connection information.
- GitHub Actions using OpenID Connect (OIDC) to authenticate to AWS without storing long-lived AWS access keys in GitHub.

![Project Bedrock Architecture](architecture.png)

The architecture diagram should be maintained at the repository root as `architecture.png`.

## Prerequisites

The following tools and access are required:

- AWS account with the necessary IAM permissions and service quotas.
- AWS CLI v2.
- Terraform 1.16.2.
- Docker Desktop.
- kubectl.
- Helm 3.
- Git and GitHub CLI.
- GitHub repository access.
- AWS IAM Identity Center (SSO) access for the administrative AWS role.

The deployment also requires an active AWS SSO session and the appropriate GitHub repository configuration.

Authenticate to AWS:

```powershell
aws sso login --profile bedrock-admin
```

Verify the active AWS identity:

```powershell
aws sts get-caller-identity --profile bedrock-admin
```

## Rehearsal on the AWS Emulator

The AWS Emulator was used to test the Terraform infrastructure configuration before provisioning resources in the production AWS account.

The rehearsal successfully created several foundational resources, including the VPC, networking components, EKS cluster, IAM resources, ECR repositories, ElastiCache Redis, and Secrets Manager configuration.

However, the CoreDNS EKS add-on remained in the creating state for more than 20 minutes. The captured Terraform output ends with a warning concerning a subsequent apply operation. It does not contain an `Apply complete!` confirmation.

The available local Terraform state snapshots also do not establish successful CoreDNS provisioning.

Therefore, this rehearsal is recorded as a **partial infrastructure provisioning attempt**, not a verified successful Terraform apply.

A subsequent Terraform plan demonstrating `No changes` has not been captured. The emulator rehearsal acceptance criteria remain outstanding.

The original apply log and local recovery state files have been retained for audit and troubleshooting purposes.

Evidence:
- `evidence/emulator-apply.txt`

## Deploy

**Production deployment is pending.** Do not run the deployment until the Terraform configuration has passed its final audit, the grading window has been confirmed, and authorization to provision real AWS resources has been obtained.

The intended deployment sequence is:

1. Authenticate to AWS using the administrative SSO profile.
2. Initialize Terraform using the configured S3 remote backend.
3. Review the Terraform execution plan.
4. Provision the infrastructure after the required approval.
5. Configure kubectl to access the EKS cluster.
6. Build and publish the Online Boutique container images to Amazon ECR through GitHub Actions.
7. Install the AWS Load Balancer Controller.
8. Deploy Online Boutique using the Helm configuration.
9. Apply the Kubernetes ingress configuration.
10. Verify application health and public access through the ALB endpoint.

Configure kubectl after the EKS cluster has been provisioned:

```powershell
aws eks update-kubeconfig --region us-east-1 --name project-bedrock-cluster --profile bedrock-admin
```

Verify cluster connectivity:

```powershell
kubectl get nodes
```

The deployment workflow is defined in:

`.github/workflows/deploy.yml`

The application configuration is maintained in:

- `src/`
- `helm-chart/`
- `helm/values-eks.yaml`
- `k8s/ingress.yaml`

The public Store URL must be recorded after the ALB has been provisioned and the application has passed its health checks.

## Pipeline

Project Bedrock uses GitHub Actions to automate infrastructure planning and application deployment.

The infrastructure workflow is maintained at:

`.github/workflows/terraform.yml`

The application deployment workflow is maintained at:

`.github/workflows/deploy.yml`

The intended pipeline includes:

- Terraform formatting and validation.
- Terraform plan generation and review.
- Production environment approval before infrastructure application.
- AWS authentication through GitHub OIDC.
- Container image builds for the application microservices.
- Image publication to Amazon ECR.
- EKS deployment and application health verification.

The production deployment environment uses an approval gate. The GitHub repository must also have the required AWS role configuration before the workflows can authenticate and deploy successfully.

## Teardown

Infrastructure teardown must follow the required order. Perform the teardown at the end of each work session where the real AWS deployment has been completed, and perform the final cleanup after grading has been published.

**1. Remove the Kubernetes ingress**

```powershell
kubectl delete -f k8s/ingress.yaml
```

Wait until the associated Application Load Balancer has disappeared from the EC2 console before continuing.

**2. Uninstall Helm releases**

```powershell
helm uninstall kps -n monitoring
helm uninstall onlineboutique -n online-boutique
helm uninstall aws-load-balancer-controller -n kube-system
```

**3. Destroy Terraform-managed infrastructure**

From the Terraform directory:

```powershell
terraform destroy
```

Review the destruction plan before confirming.

**4. Remove remaining assessment credentials and state storage**

- Delete the access key belonging to `bedrock-dev-view` if it was not removed by Terraform.
- Empty the Terraform state bucket.
- Delete the state bucket.

Do not perform final cleanup until the assessment grade has been published.

Preserve required evidence and submission information before teardown.