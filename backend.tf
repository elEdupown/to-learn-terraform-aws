# Opción Terraform Cloud
terraform {
  cloud {
    organization = var.tfc_organization
    workspaces {
      name = var.workspace_name # p.ej. "to-learn-dev"
    }
  }
}
