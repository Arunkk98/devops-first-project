proxmox_api_url   = "https://192.168.1.3:8006/api2/json"
proxmox_api_token = "terraform@pve!provider=684008d8-4e66-40d8-a539-7b05cae4d085"
proxmox_node      = "akprox"
template_id       = 100
storage_datastore = "local-lvm"

network_bridge    = "vmbr0"
network_gateway   = "192.168.1.1"
dns_servers       = ["218.248.112.97", "8.8.8.8"]

master_vm_name    = "k8s-master-01"
master_vm_id      = 200
master_ip         = "192.168.1.200"
master_cpu_cores  = 4
master_memory     = 8192
master_disk_size  = 50

worker_count      = 2
worker_names      = ["k8s-worker-01", "k8s-worker-02"]
worker_ids        = [201, 202]
worker_ips        = ["192.168.1.201", "192.168.1.202"]
worker_cpu_cores  = 8
worker_memory     = 16384
worker_disk_size  = 100
# Hostnames
master_hostname   = "k8s-master-01"
worker_hostnames  = ["k8s-worker-01", "k8s-worker-02"]
