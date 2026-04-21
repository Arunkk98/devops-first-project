# Proxmox Connection Variables
variable "proxmox_api_url" {
  description = "Proxmox API URL"
  type        = string
  sensitive   = true
}

variable "proxmox_api_token" {
  description = "Proxmox API Token"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Proxmox node name"
  type        = string
  default     = "akprox"
}

variable "template_id" {
  description = "VM template ID to clone from"
  type        = number
  default     = 100
}

variable "storage_datastore" {
  description = "Storage datastore for VM disks"
  type        = string
  default     = "local-lvm"
}

# Network Variables
variable "network_bridge" {
  description = "Network bridge for VMs"
  type        = string
  default     = "vmbr0"
}

variable "network_gateway" {
  description = "Network gateway"
  type        = string
  default     = "192.168.1.1"
}

variable "dns_servers" {
  description = "DNS servers"
  type        = list(string)
  default     = ["218.248.112.97", "8.8.8.8"]
}

# Master Node Configuration
variable "master_vm_name" {
  description = "Master VM name"
  type        = string
  default     = "k8s-master-01"
}

variable "master_vm_id" {
  description = "Master VM ID"
  type        = number
  default     = 200
}

variable "master_ip" {
  description = "Master VM IP address"
  type        = string
  default     = "192.168.1.200"
}

variable "master_cpu_cores" {
  description = "Master VM CPU cores"
  type        = number
  default     = 2
}

variable "master_memory" {
  description = "Master VM memory in MB"
  type        = number
  default     = 2048
}

variable "master_disk_size" {
  description = "Master VM disk size in GB"
  type        = number
  default     = 50
}

# Worker Nodes Configuration
variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2
}

variable "worker_names" {
  description = "Worker VM names"
  type        = list(string)
  default     = ["k8s-worker-01", "k8s-worker-02"]
}

variable "worker_ids" {
  description = "Worker VM IDs"
  type        = list(number)
  default     = [201, 202]
}

variable "worker_ips" {
  description = "Worker VM IP addresses"
  type        = list(string)
  default     = ["192.168.1.201", "192.168.1.202"]
}

variable "worker_cpu_cores" {
  description = "Worker VM CPU cores"
  type        = number
  default     = 4
}

variable "worker_memory" {
  description = "Worker VM memory in MB"
  type        = number
  default     = 4096
}

variable "worker_disk_size" {
  description = "Worker VM disk size in GB"
  type        = number
  default     = 100
}
# Hostname Configuration
variable "master_hostname" {
  description = "Master node hostname"
  type        = string
  default     = "k8s-master-01"
}

variable "worker_hostnames" {
  description = "Worker nodes hostnames"
  type        = list(string)
  default     = ["k8s-worker-01", "k8s-worker-02"]
}
