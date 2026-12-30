# Orderly Proxmox Homelab

Terraform provisions seven Ubuntu VMs, not Kubernetes itself. Target: 18 vCPU, 25 GiB RAM, 190 GiB virtual disks. Two workload control planes, two workers, Harbor, NFS/storage, and a separate kubeadm single-node management cluster for Argo CD.

## 1. Prerequisites

- Terraform 1.16.x, Proxmox API reachable from laptop, bpg/proxmox 0.120.0.
- Existing Ubuntu 24.04 cloud-init VM template (example ID 9000) on node pve, with scsi0 boot disk <=20 GiB, cloud-init drive, virtio network, QEMU guest agent installed and enabled. No existing VM IDs 101–107.
- On Proxmox check `qm list`, `pvesm status`, `ip -br addr`, `ip route`. Reserve VM addresses and VIP outside DHCP. Example IPs must be replaced to match actual LAN.

### Example template preparation (run on Proxmox shell)

Use a free VM ID. Download the official Ubuntu cloud image and verify its published checksum before importing. Do not run against an existing VM.

```sh
wget https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img
# Install libguestfs-tools if needed; customize image offline before importing.
virt-customize -a noble-server-cloudimg-amd64.img --install qemu-guest-agent
qm create 9000 --name ubuntu-2404-template --memory 2048 --cores 2 --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci
qm importdisk 9000 noble-server-cloudimg-amd64.img local-lvm
qm set 9000 --scsi0 local-lvm:vm-9000-disk-0 --ide2 local-lvm:cloudinit --boot order=scsi0 --agent enabled=1 --serial0 socket --vga serial0
qm template 9000
```
Check `qm config 9000` and adjust imported disk volume name if necessary.

## 2. Credentials and configuration

Create a Proxmox API token with permissions for cloning the template, VM configuration, storage allocation, and network access on the selected node. For initial lab troubleshooting an administrator token can work, but prefer scoped privileges and never commit the token. Privilege-separated tokens need their own ACLs as well as user permissions.

```sh
cp terraform.tfvars.example terraform.tfvars
ssh-keygen -t ed25519 # only if you do not already have a key
cat ~/.ssh/id_ed25519.pub
# Edit terraform.tfvars with actual endpoint, IPs, template ID and public key.
read -rsp 'Proxmox API token (user@realm!token=secret): ' PROXMOX_VE_API_TOKEN; echo
export PROXMOX_VE_API_TOKEN
```
Use a trusted TLS certificate and set proxmox_insecure=false where possible. The example enables insecure TLS for lab self-signed certificates only.

## 3. Deploy

```sh
make init
make fmt
make validate
make plan
# Review all seven VMs and confirm no unexpected changes.
make apply
make inventory
ansible all -i inventory.ini -m ping
```
Commit the generated .terraform.lock.hcl after successful init. Local state is intentionally used for this lab; protect and back it up. Do not commit state, plans or secrets. The API VIP is an output/inventory setting only, not configured by Terraform.

## 4. Next stage: Ansible

Install containerd and kubeadm on the two masters, two workers and argocd VM. Configure a separate three-member TLS-enabled etcd cluster on both masters and storage VM before kubeadm init. Both workload API servers must reference all three etcd endpoints via kubeadm external etcd configuration. Configure kube-vip for the reserved API VIP. Install CNI and join workers. Install NFS server on storage, NFS CSI in workload cluster, and Harbor on harbor VM. Initialize argocd VM as an independent kubeadm cluster, remove control-plane scheduling taint, install CNI and Argo CD, then register workload cluster. Use nonoverlapping pod/service CIDRs. The generated inventory includes etcd membership but no installation playbooks.

HA is limited to VM failure; all VMs share one physical host and disk. NFS, Harbor and Argo CD remain single points of failure. Small disks and RAM are intended for light lab workloads; monitor usage. Avoid placing etcd data on NFS.

## 5. Cleanup

`make destroy` deletes managed VMs and their disks; back up data first. The source template is not managed by this repository.

## Verification status

Generated scaffold; not tested against a live Proxmox API or provider binary. Run init/validate/plan before apply. Existing template settings and provider schema must be checked in your environment.



root@pam!terraform=92a73546-0e5c-4277-bb4c-6dc8da46aafe

read -rsp "Proxmox API token secret: " TOKEN_SECRET
echo

export PROXMOX_VE_API_TOKEN='root@pam!terraform='"${TOKEN_SECRET}"

unset TOKEN_SECRET