#cloud-config
package_update: true
package_upgrade: true

packages:
  - vim
  - curl
  - wget
  - git
  - net-tools
  - htop
  - ca-certificates
  - gnupg
  - lsb-release
  - python3
  - python3-pip
  - apt-transport-https

# Set hostname (will be replaced by Terraform)
hostname: ${hostname}
preserve_hostname: true

# Create user with SSH key
users:
  - name: root
    ssh_authorized_keys:
      - ${ssh_public_key}
  - name: ansible
    sudo: ALL=(ALL) NOPASSWD:ALL
    ssh_authorized_keys:
      - ${ssh_public_key}
    shell: /bin/bash

# Enable SSH
ssh_pwauth: false
disable_root: false

runcmd:
  - systemctl daemon-reload
  - systemctl restart ssh
  - echo "Kubernetes cluster node initialized" > /var/log/k8s-init.log
