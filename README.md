# Cloud Campus · AWS infrastructure

![Terraform validation](https://github.com/meeraj097/cloud_campus_terraform/actions/workflows/ci.yml/badge.svg)

Terraform provisions the AWS platform for the [Cloud Campus Java and React application](https://github.com/meeraj097/Cloud-Campus-Candidate-Registration-Web-App). The engineering focus is separation of state, networking, identity and Kubernetes delivery.

```mermaid
flowchart TD
  S[S3 remote state] --- V[Development environment]
  V --> N[VPC and subnets]
  N --> K[EKS and node group]
  N --> D[Private RDS PostgreSQL]
  V --> R[ECR registries]
  V --> I[IAM and workload identity]
  K --> A[Argo CD installation]
  A --> G[GitOps root application]
```

| Root directory | Responsibility | Dependency |
| --- | --- | --- |
| terraform-bootstrap | Versioned S3 state bucket, encryption and public-access block | An independently available backend for initial state |
| environments/dev | VPC, EKS, IAM, ECR, RDS, Route 53 and ACM | State bucket, AWS identity and site-specific configuration |
| environments/argocd-dev | Install Argo CD with Helm | Reachable EKS API and cluster access |
| environments/argocd-bootstrap | Register the GitOps root application | Argo CD installed, Application CRD available |

## Verify a checkout

Use Terraform 1.15 or later and the committed provider lock files. Run the following for any root directory. CI runs it for all four.

```bash
terraform -chdir=environments/dev init -backend=false -input=false -lockfile=readonly
terraform -chdir=environments/dev validate
```

## Prepare an account-specific plan

1. Select your AWS identity and verify the account and region. The checked-in development configuration uses us-west-2 and two availability zones. Review every backend bucket, domain, cluster name, IAM policy, and GitOps revision for your account.
2. Supply an existing state bucket to initialize each root. For a fresh bootstrap with a distinct backend, set the managed bucket name in terraform-bootstrap/main.tf and point backend initialization at an already available state bucket. Existing installations must retain their state location.
3. In environments/dev copy site.auto.tfvars.example to site.auto.tfvars. Set your domain and Jenkins instance ID. This overrides the historical dev values and enables seven-day backups and RDS deletion protection.
4. Run a plan from the dev root with your own state bucket. Review resource replacements, IAM permissions and estimated spend before any apply.

```bash
terraform -chdir=environments/dev init -reconfigure -backend-config="bucket=YOUR_EXISTING_STATE_BUCKET"
terraform -chdir=environments/dev plan -out=dev.tfplan
terraform -chdir=environments/dev show dev.tfplan
```

5. For deployment, apply only the reviewed plan in your own environment. Once EKS is ready, initialize and review the two Argo CD roots in table order. Their manifests are maintained in [Cloud Campus GitOps](https://github.com/meeraj097/fullstack-devops-application-gitops).

## Production review

The dev configuration enables a public EKS API alongside private access. Scope the endpoint to approved networks or establish private administration access. Review broad node security-group rules and IAM permissions, verify DNS ownership, and choose a final snapshot policy and restore drill for RDS before using real data. Terraform validation checks configuration and provider schemas. Deployment, failover and recovery require an AWS environment.
