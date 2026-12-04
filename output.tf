output "vm_public_ip" {
  description = "Endereço IP publico da maquina virtual"
  value       = oci_core_instance.lab_vm.public_ip
}

output "web_url" {
  description = "URL de acesso ao servidor web Nginx"
  value       = "http://${oci_core_instance.lab_vm.public_ip}"
}