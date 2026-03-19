variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "env" {
  description = "Environment (dev or prod)"
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env must be dev or prod."
  }
}

variable "subnet_cidr" {
  description = "Primary CIDR for the subnet"
  type        = string
  default     = "10.0.0.0/20"
}

variable "pods_cidr" {
  description = "Secondary CIDR for GKE pods"
  type        = string
  default     = "10.1.0.0/16"
}

variable "services_cidr" {
  description = "Secondary CIDR for GKE services"
  type        = string
  default     = "10.2.0.0/20"
}

variable "iam_user_roles" {
  description = "Map of user email to list of IAM roles"
  type        = map(list(string))
  default     = {}
}

variable "master_cidr" {
  description = "CIDR for GKE master nodes (must be /28)"
  type        = string
  default     = "172.16.0.0/28"
}

variable "cloudsql_version" {
  description = "CloudSQL PostgreSQL version"
  type        = string
  default     = "POSTGRES_15"
}

variable "cloudsql_tier" {
  description = "CloudSQL machine tier"
  type        = string
  default     = "db-f1-micro"
}

variable "cloudsql_ha" {
  description = "Enable high availability for CloudSQL"
  type        = bool
  default     = false
}

variable "cloudsql_disk_size" {
  description = "CloudSQL disk size in GB"
  type        = number
  default     = 10
}

variable "alert_emails" {
  description = "Emails for monitoring alert notifications"
  type        = list(string)
}
