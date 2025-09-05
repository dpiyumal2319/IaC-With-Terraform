# variables.tf

variable "db_name" {
  description = "The name of the MySQL database"
  type        = string
  default     = "webappdb"
}

variable "db_user" {
  description = "The user for the MySQL database"
  type        = string
  default     = "user"
}

variable "db_password" {
  description = "The password for the MySQL database user"
  type        = string
  sensitive   = true
  default     = "password123"
}

variable "db_root_password" {
  description = "The root password for the MySQL database"
  type        = string
  sensitive   = true
  default     = "rootpassword123"
}