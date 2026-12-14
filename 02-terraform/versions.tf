terraform {
  required_version = ">= 1.6"
  required_providers {
    libvirt = { source = "dmacvicar/libvirt", version = "0.8.3" } # pinned exactly; 0.9 is a rewrite
    local   = { source = "hashicorp/local", version = "2.5.2" }
  }
  backend "local" {
    path = "/var/lib/tfstate/lab/terraform.tfstate" # outside the repo and the Jenkins workspace
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}