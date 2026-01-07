variable "job_name" {
  description = "The name to use for the job. Defaults to pack name."
  type        = string
  default     = ""
}

variable "region" {
  description = "The region where the job should be placed."
  type        = string
  default     = ""
}

variable "datacenters" {
  description = "A list of datacenters in the region which are eligible for task placement."
  type        = list(string)
  default     = ["*"]
}

variable "count" {
  description = "Number of Garage instances to deploy."
  type        = number
  default     = 3
}

variable "garage_version" {
  description = "Garage Docker image tag."
  type        = string
  default     = "v1.0.1"
}

variable "rpc_secret" {
  description = "32-byte hex-encoded secret for RPC communication between nodes. Generate with: openssl rand -hex 32"
  type        = string
}

variable "replication_factor" {
  description = "Replication factor for data. Use 1 for single-node, 3 for production clusters."
  type        = number
  default     = 3
}

variable "db_engine" {
  description = "Database engine for metadata storage (lmdb or sqlite)."
  type        = string
  default     = "lmdb"
}

variable "block_size" {
  description = "Size of data blocks in bytes."
  type        = number
  default     = 1048576
}

variable "register_service" {
  description = "If true, register services with Nomad for service discovery."
  type        = bool
  default     = true
}

variable "service_name" {
  description = "The service name for Garage."
  type        = string
  default     = "garage"
}

variable "service_tags" {
  description = "Tags to apply to the S3 API service."
  type        = list(string)
  default     = ["s3", "storage"]
}

variable "s3_api_port" {
  description = "Port for S3 API (0 for dynamic)."
  type        = number
  default     = 0
}

variable "rpc_port" {
  description = "Port for RPC communication between nodes (0 for dynamic)."
  type        = number
  default     = 0
}

variable "web_port" {
  description = "Port for S3 web/static hosting (0 for dynamic)."
  type        = number
  default     = 0
}

variable "admin_port" {
  description = "Port for admin API (0 for dynamic)."
  type        = number
  default     = 0
}

variable "cpu" {
  description = "CPU allocation in MHz."
  type        = number
  default     = 500
}

variable "memory" {
  description = "Memory allocation in MB."
  type        = number
  default     = 512
}

variable "data_dir" {
  description = "Host path for data storage. Must exist on all nodes."
  type        = string
  default     = "/var/lib/garage/data"
}

variable "metadata_dir" {
  description = "Host path for metadata storage. Must exist on all nodes."
  type        = string
  default     = "/var/lib/garage/meta"
}

variable "admin_token" {
  description = "Bearer token for admin API authentication. Leave empty to disable admin API."
  type        = string
  default     = ""
}

variable "bootstrap_peers" {
  description = "Initial peers to connect to (optional, uses Nomad service discovery by default)."
  type        = list(string)
  default     = []
}
