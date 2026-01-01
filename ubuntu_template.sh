#!/bin/bash

# ===== CONFIG =====
VMID=9000
VMNAME="ubuntu-noble-template"
MEMORY=2048
CORES=2
BRIDGE="vmbr0"
STORAGE="local-lvm"
IMAGE_URL="https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
IMAGE_FILE="noble-server-cloudimg-amd64.img"

# ==================

set -e

echo "▶ Downloading Ubuntu cloud image..."
cd /root
if [ ! -f "$IMAGE_FILE" ]; then
    wget "$IMAGE_URL"
else
    echo "✔ Image already exists"
fi

echo "▶ Creating VM $VMID..."
qm create $VMID \
    --name "$VMNAME" \
    --memory $MEMORY \
    --cores $CORES \
    --net0 virtio,bridge=$BRIDGE \
    --scsihw virtio-scsi-pci \
    --agent enabled=1

echo "▶ Importing disk..."
qm importdisk $VMID "$IMAGE_FILE" $STORAGE

echo "▶ Attaching disk..."
qm set $VMID --scsi0 $STORAGE:vm-$VMID-disk-0

echo "▶ Adding Cloud-Init..."
qm set $VMID --ide2 $STORAGE:cloudinit

echo "▶ Setting boot order..."
qm set $VMID --boot order=scsi0

echo "▶ Serial console setup..."
qm set $VMID --serial0 socket --vga serial0

echo "▶ Setting Cloud-Init defaults..."
qm set $VMID \
    --ciuser ubuntu \
    --cipassword ubuntu \
    --ipconfig0 ip=dhcp

echo "▶ Converting VM to template..."
qm template $VMID

echo "✅ Template VM $VMID created successfully!"
