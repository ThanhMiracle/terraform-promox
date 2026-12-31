proxmox_endpoint = "https://100.127.90.60:8006/"
proxmox_insecure = true

node_name      = "pve"
template_id    = 9001
gateway        = "192.168.1.1"
dns_domain     = "lab.local"
api_vip        = "192.168.1.100"
ssh_public_key = "~/.ssh/id_ed25519.pub"

vms = {
  "k8s-master-01" = {
    id     = 101
    cores  = 2
    memory = 2048
    disk   = 20
    ip     = "192.168.1.101/24"
    role   = "control_plane"
  }

  "k8s-master-02" = {
    id     = 102
    cores  = 2
    memory = 2048
    disk   = 20
    ip     = "192.168.1.102/24"
    role   = "control_plane"
  }

  "k8s-master-03" = {
    id     = 111
    cores  = 2
    memory = 2048
    disk   = 20
    ip     = "192.168.1.111/24"
    role   = "control_plane"
  }

  "k8s-worker-01" = {
    id     = 103
    cores  = 4
    memory = 4096
    disk   = 30
    ip     = "192.168.1.103/24"
    role   = "worker"
  }

  "k8s-worker-02" = {
    id     = 104
    cores  = 4
    memory = 4096
    disk   = 30
    ip     = "192.168.1.104/24"
    role   = "worker"
  }

  "harbor-01" = {
    id     = 105
    cores  = 2
    memory = 4096
    disk   = 30
    ip     = "192.168.1.105/24"
    role   = "harbor"
  }

  "storage-01" = {
    id     = 106
    cores  = 1
    memory = 1024
    disk   = 30
    ip     = "192.168.1.106/24"
    role   = "storage"
  }

  "argocd-01" = {
    id     = 107
    cores  = 2
    memory = 2048
    disk   = 30
    ip     = "192.168.1.107/24"
    role   = "argocd"
  }

  "jenkins-01" = {
    id     = 108
    cores  = 2
    memory = 4096
    disk   = 30
    ip     = "192.168.1.108/24"
    role   = "jenkins"
  }

  "postgresql-01" = {
    id     = 109
    cores  = 2
    memory = 2048
    disk   = 30
    ip     = "192.168.1.109/24"
    role   = "postgresql"
  }

  "redis-01" = {
    id     = 110
    cores  = 1
    memory = 1024
    disk   = 10
    ip     = "192.168.1.110/24"
    role   = "redis"
  }
}