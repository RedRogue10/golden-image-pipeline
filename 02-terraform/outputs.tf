output "vm_ips" {
  value = { for d in libvirt_domain.vm : d.name => d.network_interface[0].addresses[0] }
}