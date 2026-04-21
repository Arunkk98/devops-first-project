terraform {
  required_version = ">= 1.0"
  
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.66.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
  
  backend "local" {
    path = "terraform.tfstate"
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_api_url
  api_token = var.proxmox_api_token
  insecure  = true
  
  ssh {
    agent    = true
    username = "root"
  }
}

# Read your SSH public key (single declaration)
data "local_file" "ssh_public_key" {
  filename = pathexpand("~/.ssh/id_rsa.pub")
}

resource "random_string" "cluster_token" {
  length  = 8
  special = false
}

# Template for cloud-init with hostname for MASTER
data "template_file" "cloud_init_master" {
  template = file("${path.module}/cloud-init.tpl")
  vars = {
    hostname        = var.master_hostname
    ssh_public_key  = chomp(data.local_file.ssh_public_key.content)
  }
}

# Template for cloud-init with hostname for WORKER 1
data "template_file" "cloud_init_worker1" {
  template = file("${path.module}/cloud-init.tpl")
  vars = {
    hostname        = var.worker_hostnames[0]
    ssh_public_key  = chomp(data.local_file.ssh_public_key.content)
  }
}

# Template for cloud-init with hostname for WORKER 2
data "template_file" "cloud_init_worker2" {
  template = file("${path.module}/cloud-init.tpl")
  vars = {
    hostname        = var.worker_hostnames[1]
    ssh_public_key  = chomp(data.local_file.ssh_public_key.content)
  }
}

# Cloud-init file for MASTER
resource "proxmox_virtual_environment_file" "cloud_init_master" {
  content_type = "snippets"
  datastore_id = "hdd1tb"
  node_name    = var.proxmox_node
  
  source_raw {
    data      = data.template_file.cloud_init_master.rendered
    file_name = "cloud-init-master-${random_string.cluster_token.result}.yaml"
  }
}

# Cloud-init file for WORKER 1
resource "proxmox_virtual_environment_file" "cloud_init_worker1" {
  content_type = "snippets"
  datastore_id = "hdd1tb"
  node_name    = var.proxmox_node
  
  source_raw {
    data      = data.template_file.cloud_init_worker1.rendered
    file_name = "cloud-init-worker1-${random_string.cluster_token.result}.yaml"
  }
}

# Cloud-init file for WORKER 2
resource "proxmox_virtual_environment_file" "cloud_init_worker2" {
  content_type = "snippets"
  datastore_id = "hdd1tb"
  node_name    = var.proxmox_node
  
  source_raw {
    data      = data.template_file.cloud_init_worker2.rendered
    file_name = "cloud-init-worker2-${random_string.cluster_token.result}.yaml"
  }
}

# Master Node
resource "proxmox_virtual_environment_vm" "k8s_master" {
  name        = var.master_vm_name
  description = "Kubernetes Master Node - Production"
  tags        = ["k8s", "master", "production", "terraform"]
  
  node_name = var.proxmox_node
  vm_id     = var.master_vm_id
  
  clone {
    vm_id = var.template_id
    full  = true
  }
  
  agent {
    enabled = true
  }
  
  cpu {
    cores = var.master_cpu_cores
    type  = "host"
  }
  
  memory {
    dedicated = var.master_memory
  }
  
  disk {
    datastore_id = var.storage_datastore
    interface    = "scsi0"
    size         = var.master_disk_size
  }
  
  network_device {
    bridge = var.network_bridge
    model  = "virtio"
  }
  
  initialization {
    ip_config {
      ipv4 {
        address = "${var.master_ip}/24"
        gateway = var.network_gateway
      }
    }
    
    dns {
      servers = var.dns_servers
    }
    
    user_data_file_id = proxmox_virtual_environment_file.cloud_init_master.id
  }
}

# Worker Node 1
resource "proxmox_virtual_environment_vm" "k8s_worker1" {
  count = var.worker_count >= 1 ? 1 : 0
  
  name        = var.worker_names[0]
  description = "Kubernetes Worker Node - Production"
  tags        = ["k8s", "worker", "production", "terraform"]
  
  node_name = var.proxmox_node
  vm_id     = var.worker_ids[0]
  
  clone {
    vm_id = var.template_id
    full  = true
  }
  
  agent {
    enabled = true
  }
  
  cpu {
    cores = var.worker_cpu_cores
    type  = "host"
  }
  
  memory {
    dedicated = var.worker_memory
  }
  
  disk {
    datastore_id = var.storage_datastore
    interface    = "scsi0"
    size         = var.worker_disk_size
  }
  
  network_device {
    bridge = var.network_bridge
    model  = "virtio"
  }
  
  initialization {
    ip_config {
      ipv4 {
        address = "${var.worker_ips[0]}/24"
        gateway = var.network_gateway
      }
    }
    
    dns {
      servers = var.dns_servers
    }
    
    user_data_file_id = proxmox_virtual_environment_file.cloud_init_worker1.id
  }
}

# Worker Node 2
resource "proxmox_virtual_environment_vm" "k8s_worker2" {
  count = var.worker_count >= 2 ? 1 : 0
  
  name        = var.worker_names[1]
  description = "Kubernetes Worker Node - Production"
  tags        = ["k8s", "worker", "production", "terraform"]
  
  node_name = var.proxmox_node
  vm_id     = var.worker_ids[1]
  
  clone {
    vm_id = var.template_id
    full  = true
  }
  
  agent {
    enabled = true
  }
  
  cpu {
    cores = var.worker_cpu_cores
    type  = "host"
  }
  
  memory {
    dedicated = var.worker_memory
  }
  
  disk {
    datastore_id = var.storage_datastore
    interface    = "scsi0"
    size         = var.worker_disk_size
  }
  
  network_device {
    bridge = var.network_bridge
    model  = "virtio"
  }
  
  initialization {
    ip_config {
      ipv4 {
        address = "${var.worker_ips[1]}/24"
        gateway = var.network_gateway
      }
    }
    
    dns {
      servers = var.dns_servers
    }
    
    user_data_file_id = proxmox_virtual_environment_file.cloud_init_worker2.id
  }
}

# Outputs
output "vm_ips" {
  value = {
    master  = var.master_ip
    worker1 = var.worker_ips[0]
    worker2 = var.worker_ips[1]
  }
}

output "vm_ids" {
  value = {
    master  = var.master_vm_id
    worker1 = var.worker_ids[0]
    worker2 = var.worker_ids[1]
  }
}

output "ssh_connection" {
  value = {
    master  = "ssh root@${var.master_ip}"
    worker1 = "ssh root@${var.worker_ips[0]}"
    worker2 = "ssh root@${var.worker_ips[1]}"
  }
}

output "hostnames" {
  value = {
    master  = var.master_hostname
    worker1 = var.worker_hostnames[0]
    worker2 = var.worker_hostnames[1]
  }
}
