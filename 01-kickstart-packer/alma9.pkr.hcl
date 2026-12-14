packer {
  required_plugins {
    qemu = {
      source  = "github.com/hashicorp/qemu"
      version = ">= 1.1.0"
    }
  }
}

locals {
  image_name = "alma9-golden-${var.image_version}"
}

# commented out settings are default values already
source "qemu" "alma9" {
  qemu_binary      = "/usr/libexec/qemu-kvm" 
  iso_url          = var.iso_path
  iso_checksum     = var.iso_checksum
  output_directory = "output/${local.image_name}"
  vm_name          = "${local.image_name}.qcow2"
#  format           = "qcow2"
  disk_size        = "30G"
#  disk_interface   = "virtio"
#  net_device       = "virtio-net"
  machine_type     = "q35"
  accelerator      = "kvm"
  cpus             = 2
  memory           = 2048
  headless         = true
  cpu_model        = "host"                    # give the VM the real CPU (AlmaLinux 9 needs x86-64-v2)

  efi_boot          = true
  efi_firmware_code = "/usr/share/edk2/ovmf/OVMF_CODE.fd"
  efi_firmware_vars = "/usr/share/edk2/ovmf/OVMF_VARS.fd"

  http_directory = "http"
  boot_wait      = "5s"
  boot_command = [
    "<up>e",
    "<down><down><end>",
    " inst.text inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg",
    "<leftCtrlOn>x<leftCtrlOff>"
  ]


  ssh_username         = "ansible"
  ssh_private_key_file = var.ssh_key_file
  ssh_timeout          = "40m"
  shutdown_command     = "sudo shutdown -P now"
}

build {
  sources = ["source.qemu.alma9"]

  provisioner "shell" {
    execute_command = "sudo -E bash '{{ .Path }}'"
    script          = "scripts/cleanup.sh"
  }

  post-processor "manifest" {
    output = "output/manifest.json"
  }
} 