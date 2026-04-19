# User Management Infrastructure

Terraform scripts to deploy the User Management application to Google Cloud Platform.

## Resources Provisioned
- **Google Cloud SQL**: Postgres instance.
- **Google Cloud Run**: 
    - Backend service running the Go app.
    - Frontend service running the Nginx web server.

## Setup
1. Authenticate with GCP: `gcloud auth application-default login`.
2. Update `variables.tf` or provide a `terraform.tfvars` file.
3. Run `terraform init`.
4. Run `terraform apply`.
