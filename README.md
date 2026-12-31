# Orderly Proxmox Homelab

Terraform provisions eleven Ubuntu VMs with 24 vCPUs, 28 GiB of RAM and 280 GiB of virtual disks. The lab includes three workload control planes, two workers, Harbor, NFS/storage, Argo CD, Jenkins, PostgreSQL and Redis.

## 1. Prerequisites

- Terraform 1.16.x, Proxmox API reachable from laptop, bpg/proxmox 0.120.0.
- Existing Ubuntu 24.04 cloud-init VM template (example ID 9000) on node pve, with scsi0 boot disk <=20 GiB, cloud-init drive, virtio network, QEMU guest agent installed and enabled. For a fresh deployment, reserve IDs 101–111.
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
ssh-keygen -t ed25519 # only if you do not already have a key
cat ~/.ssh/id_ed25519.pub
# Edit terraform.tfvars with actual endpoint, IPs, template ID and public key.
read -rsp 'Proxmox API token (user@realm!token=secret): ' PROXMOX_VE_API_TOKEN; echo
export PROXMOX_VE_API_TOKEN
```
Use a trusted TLS certificate and set proxmox_insecure=false where possible. The example enables insecure TLS for lab self-signed certificates only.

## 3. Deploy

When migrating an existing lab, use its current Terraform state. The `moved` block maps `module.vm["monitoring-01"]` to `module.vm["jenkins-01"]`. Expect an in-place update of VM 108 to 4096 MiB RAM with the same 2 vCPUs, 30 GiB disk and IP `192.168.1.108`. Generate a fresh plan and stop if it proposes destroying or replacing the VM.

```sh
make init
make fmt
make validate
make plan
# Review the plan for unexpected changes before applying.
make apply
make inventory
ansible all -i inventory.ini -m ping
```
Commit the generated .terraform.lock.hcl after successful init. Local state is intentionally used for this lab; protect and back it up. Do not commit state, plans or secrets. The API VIP is an output/inventory setting only, not configured by Terraform.

## 4. Next stage: Ansible

Use the inventory and playbooks in `../orderly-ansible`. For an existing lab, follow the [Jenkins migration steps](../orderly-ansible/README.md#jenkins) after the guest reports the new memory. The Ansible common stage updates the guest hostname and the Jenkins stage replaces the old monitoring services.

All VMs share one physical host and disk. Back up Jenkins home and the other services independently.

## 5. Cleanup

`make destroy` deletes managed VMs and their disks; back up data first. The source template is not managed by this repository.

root@pam!terraform=92a73546-0e5c-4277-bb4c-6dc8da46aafe

read -rsp "Proxmox API token secret: " TOKEN_SECRET
echo

export PROXMOX_VE_API_TOKEN='root@pam!terraform='"${TOKEN_SECRET}"

unset TOKEN_SECRET