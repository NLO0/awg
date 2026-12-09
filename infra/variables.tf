variable "tenancy_ocid" {
  type = string
}

variable "user_ocid" {
  type = string
}

variable "fingerprint" {
  type = string
}

variable "private_key_path" {
  type = string
}

variable "region" {
  type = string
}

variable "compartment_ocid" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "ssh_ingress_cidr" {
  description = "Allowed SSH source CIDR; restrict to your public IPv4/32."
  type        = string
  default     = "0.0.0.0/0"
}

variable "availability_domain_number" {
  description = "1-based availability domain index."
  type        = number
  default     = 1
}
