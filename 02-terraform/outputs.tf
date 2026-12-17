output "vm_ips" {
  value = {
    for d in libvirt_domain.vm :
    d.name => try([for a in d.network_interface[0].addresses : a if can(regex("^\\d+\\.\\d+\\.\\d+\\.\\d+$", a))][0], "")
  }
}