# Your SSH key
variable "SSH_PUBLIC_KEY_NAME" {
  default     = ""
  description = "The name(ID) of your SSH public key to be used."
}
// Magic Value for Catalog Validation that initializes Terraform with a specific version.
// Only needed in IBM catalog.
variable "TF_VERSION" {
  default     = "1.6.6"
  description = "Terraform version to be used in validation."
}

// IBM Regions
variable "REGION" {
  type        = string
  default     = "us-east"
  description = "Deployment region."
}

// IBM availability zones
variable "ZONE_1" {
  type        = string
  default     = "us-east-1"
  description = "Deployment zone. Currently only a single zone is supported."
}

// IBM availability zones
variable "ZONE_2" {
  type        = string
  default     = "us-east-2"
  description = "Deployment zone. Currently only a single zone is supported."
}

variable "VPC" {
  type        = string
  default     = "vpc name"
  description = "Name of the VPC you want to deploy a FortiGate into."
}


// Zone 1 Subnets
variable "SUBNET_1_Z1" {
  type        = string
  default     = ""
  description = "The ID of the Primary, Public Subnet Used for port1 on the FortiGate."
}
variable "SUBNET_2_Z1" {
  type        = string
  default     = ""
  description = "The ID of the Secondary, Private Subnet Used for port2 on the FortiGate."
}
variable "SUBNET_3_Z1" {
  type        = string
  default     = ""
  description = "The ID of the Subnet for the HA heartbeat mechanism. Tied to Port3."
}
variable "SUBNET_4_Z1" {
  type        = string
  default     = ""
  description = "The ID of the Subnet used for the HA management subnet. Tied to Port4."
}

// Zone 2 Subnets
variable "SUBNET_1_Z2" {
  type        = string
  default     = ""
  description = "The ID of the Primary, Public Subnet Used for port1 on the FortiGate."
}
variable "SUBNET_2_Z2" {
  type        = string
  default     = ""
  description = "The ID of the Secondary, Private Subnet Used for port2 on the FortiGate."
}
variable "SUBNET_3_Z2" {
  type        = string
  default     = ""
  description = "The ID of the Subnet for the HA heartbeat mechanism. Tied to Port3."
}
variable "SUBNET_4_Z2" {
  type        = string
  default     = ""
  description = "The ID of the Subnet used for the HA management subnet. Tied to Port4."
}


variable "NETMASK" {
  type        = string
  default     = "255.255.255.0"
  description = "Subnet mask for the static IP address and NIC of each FortiGate."
}

variable "FGT1_STATIC_IP_PORT1" {
  type        = string
  default     = ""
  description = "Static IP assignment for Port 1 of the Primary (ACTIVE) FortiGate."
}
variable "FGT1_STATIC_IP_PORT2" {
  type        = string
  default     = ""
  description = "Static IP assignment for Port 2 of the Primary (ACTIVE) FortiGate."
}
// Used for HA Heartbeat mechanism.
variable "FGT1_STATIC_IP_PORT3" {
  type        = string
  default     = ""
  description = "Port used for the HA Heartbeat mechanism."
}
// Used as the HA Management port.
variable "FGT1_STATIC_IP_PORT4" {
  type        = string
  default     = ""
  description = "HA management port."
}
variable "FGT1_PORT4_MGMT_GATEWAY" {
  type        = string
  default     = ""
  description = "Gateway for Port 4 (HA management port) on the primary (ACTIVE) FortiGate."
}
// FortiGate 2 (PASSIVE) PORTS
variable "FGT2_STATIC_IP_PORT1" {
  type        = string
  default     = ""
  description = "STATIC IP Assignment for Port 1 on the Secondary (PASSIVE) FortiGate."
}
variable "FGT2_STATIC_IP_PORT2" {
  type        = string
  default     = ""
  description = "STATIC IP Assignment for Port 2 on the Secondary (PASSIVE) FortiGate."
}
// Used for HA Heartbeat mechanism.
variable "FGT2_STATIC_IP_PORT3" {
  type        = string
  default     = ""
  description = "Port used for the HA Heartbeat mechanism."
}
// Used as the HA management port.
variable "FGT2_STATIC_IP_PORT4" {
  type        = string
  default     = ""
  description = "HA management port."
}
variable "FGT2_PORT4_MGMT_GATEWAY" {
  type        = string
  default     = ""
  description = "Gateway for Port 4 (HA management port) on the secondary (PASSIVE) FortiGate."
}

variable "RESOURCE_GRP" {
  type        = string
  default     = "Default"
  description = "The RESOURCE Group Name to attach to the FortiGate instances."
}

variable "PAR_ADDRESS_COUNT" {
  type        = string
  default     = "4"
  description = "The number of IPv4 addresses in the public address range (PAR). Must be a power of 2, up to 256. To NOT create a PAR, specify 0."

  validation {
    condition     = contains(["0", "1", "2", "4", "8", "16", "32", "64", "128", "256"], var.PAR_ADDRESS_COUNT)
    error_message = "PAR_ADDRESS_COUNT must be 0 (no PAR) or a power of 2 up to 256: 1, 2, 4, 8, 16, 32, 64, 128, or 256."
  }
}

data "ibm_resource_group" "rg" {
  name = var.RESOURCE_GRP
}

// For easy identification, the name of the cluster uses the format cluster-name-resource-randomSuffix."
// Name must be lowercase.
variable "CLUSTER_NAME" {
  type        = string
  default     = "fortigate-par-resource"
  description = "Name of the cluster (must be lowercase). For easy identification, the format cluster-name-resource-randomSuffix is used."
}
// Random suffix to avoid cluster name collisions and help identify the  cluster.
resource "random_string" "random_suffix" {
  length           = 4
  special          = true
  override_special = ""
  min_lower        = 4
}

variable "IBMCLOUD_API_KEY" {
  default     = ""
  description = "IBM Cloud API key used by Terraform to provision cross-zone VPC resources and injected into FortiOS for SDN Connector failover operations. Requires VPC Infrastructure Services Editor role, Resource Group Viewer role on the target resource group, and Catalog software deployment permissions. FortiOS uses this key at runtime to update VPC routing table routes (PAR next-hop) and rebind floating IPs across zones during failover."
}

// Default Instance type
// See: https://cloud.ibm.com/docs/vpc?topic=vpc-profiles
variable "PROFILE" {
  default     = "cx2-2x4"
  description = "VM size and family. See README for links to documentation on IBM instance types."
}

// Specify the Version CRN for the Catalog offering representing the Licensed Fortinet HA Firewall.
variable "CATALOG_OFFERING_VERSION_CRN" {
  default     = ""
  description = "IBM Cloud Licensed Firewall Version CRN"
}

// Specify the Plan CRN for the Catalog offering representing the Licensed Fortinet HA Firewall.
variable "CATALOG_OFFERING_PLAN_CRN" {
  default     = ""
  description = "IBM Cloud Licensed Firewall Plan CRN"
}



// CI pipeline variables — not used in production deployments.
// CI_MODE=true adds a temporary inbound SSH rule on the public security group,
// locked to CI_ALLOWED_CIDR (the pipeline worker's public IP), so acceptance
// tests can SSH into the FortiGates. Never set these in production.
variable "CI_MODE" {
  type        = bool
  default     = false
  description = "When true, opens inbound TCP 22 on the public SG for CI acceptance tests. Never enable in production."
}
variable "CI_ALLOWED_CIDR" {
  type        = string
  default     = ""
  description = "CIDR block locked to the pipeline worker's public IP (e.g. '1.2.3.4/32'). Only used when CI_MODE=true."
}
