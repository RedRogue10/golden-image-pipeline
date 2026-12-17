locals {
  ovmf_code = "/usr/share/edk2/ovmf/OVMF_CODE.fd"
  ovmf_vars = "/usr/share/edk2/ovmf/OVMF_VARS.fd"
  gib       = 1024 * 1024 * 1024
}

resource "libvirt_volume" "base" {
  name   = basename(var.golden_image)
  pool   = var.pool
  source = var.golden_image
  format = "qcow2"
}

resource "libvirt_volume" "os" {
  count          = var.vm_count
  name           = "${var.prefix}-${count.index + 1}-os.qcow2"
  pool           = var.pool
  base_volume_id = libvirt_volume.base.id
  size           = 30 * local.gib
  format         = "qcow2"
}

resource "libvirt_volume" "data1" {
  count  = var.vm_count
  name   = "${var.prefix}-${count.index + 1}-data1.qcow2"
  pool   = var.pool
  size   = 5 * local.gib
  format = "qcow2"
}

resource "libvirt_volume" "data2" {
  count  = var.vm_count
  name   = "${var.prefix}-${count.index + 1}-data2.qcow2"
  pool   = var.pool
  size   = 5 * local.gib
  format = "qcow2"
}

resource "libvirt_cloudinit_disk" "init" {
  count = var.vm_count
  name  = "${var.prefix}-${count.index + 1}-init.iso"
  pool  = var.pool
  user_data = templatefile("${path.module}/templates/cloud_init.yml.tftpl", {
    hostname = "${var.prefix}-${count.index + 1}"
    ssh_key  = trimspace(file(pathexpand(var.ssh_pubkey)))
  })
}

resource "libvirt_domain" "vm" {
  count      = var.vm_count
  name       = "${var.prefix}_${count.index + 1}"
  machine    = "q35"
  memory     = 2048
  vcpu       = 2
  qemu_agent = false
  firmware   = local.ovmf_code

  nvram {
    file     = "/var/lib/libvirt/qemu/nvram/${var.prefix}-${count.index + 1}_VARS.fd"
    template = local.ovmf_vars
  }

  cloudinit = libvirt_cloudinit_disk.init[count.index].id
  cpu { mode = "host-passthrough" }

  xml {
    xslt = file("${path.module}/templates/cdrom-sata.xsl")   # q35 has no IDE: move the cloud-init CD-ROM to SATA
  }
  
  network_interface {
    network_name   = "default"
    wait_for_lease = true
  }

  disk { volume_id = libvirt_volume.os[count.index].id }
  disk { volume_id = libvirt_volume.data1[count.index].id }
  disk { volume_id = libvirt_volume.data2[count.index].id }

  console {
    type        = "pty"
    target_port = "0"
  }
  graphics {
  type        = "vnc"
  listen_type = "address"
  }
}

resource "local_file" "inventory" {
  filename = "${path.module}/../03-ansible/inventory/hosts.yml"
  content = templatefile("${path.module}/templates/inventory.yml.tftpl", {
    names = libvirt_domain.vm[*].name
    ips = [
      for d in libvirt_domain.vm :
      [for a in d.network_interface[0].addresses : a if can(regex("^\\d+\\.\\d+\\.\\d+\\.\\d+$", a))][0]
    ]
  })
}