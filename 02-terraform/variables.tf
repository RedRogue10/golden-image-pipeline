variable "vm_count" { default = 2 }
variable "prefix" { default = "cis" }
variable "pool" { default = "lab" }
variable "golden_image" { description = "Path to the Packer qcow2" }
variable "ssh_pubkey" { default = "~/.ssh/id_ed25519.pub" } # the Ansible key