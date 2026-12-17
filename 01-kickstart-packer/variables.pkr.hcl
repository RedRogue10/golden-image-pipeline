variable "iso_path" {
  type    = string
  default = "/var/lib/libvirt/images/AlmaLinux-9.9-x86_64-minimal.iso"

}

variable "iso_checksum" {
  type    = string
  default = "sha256:0a0929bd4bbad481fe30066278aa66534a1d7a219a39c0495f0d51f82511bfd5"
}

variable "image_version" {
  type    = string
  default = "0.0.0"
}

variable "ssh_key_file" {
  type    = string
  default = "build_key"
}