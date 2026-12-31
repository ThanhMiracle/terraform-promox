terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}

resource "proxmox_virtual_environment_vm" "this" {
  name      = var.name
  node_name = var.node_name
  vm_id     = var.vm.id
  tags      = ["orderly", var.vm.role]
  started   = true
  on_boot   = true

  clone {
    vm_id        = var.template_id
    full         = true
    datastore_id = var.datastore
  }

  cpu {
    cores = var.vm.cores
    type  = "host"
  }

  memory {
    dedicated = var.vm.memory
    floating  = 0
  }

  agent {
    enabled = true
  }

  disk {
    datastore_id = var.datastore
    interface    = "scsi0"
    size         = var.vm.disk
    discard      = "on"
  }

  network_device {
    bridge = var.bridge
    model  = "virtio"
  }

  initialization {
    datastore_id = var.datastore

    dns {
      domain  = var.dns_domain
      servers = var.dns_servers
    }

    ip_config {
      ipv4 {
        address = var.vm.ip
        gateway = var.gateway
      }
    }

    user_account {
      username = var.username
      keys     = [trimspace(file(pathexpand(var.ssh_public_key)))]
    }
  }
}

output "id" {
  value = proxmox_virtual_environment_vm.this.vm_id
}