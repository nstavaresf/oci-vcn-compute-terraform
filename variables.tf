variable "compartment_ocid" {
  description = "OCID do Compartment atribuido no LiveLabs Sandbox"
  type        = string
}

variable "ssh_public_key" {
  description = "Chave pública SSH para acesso remoto na VM Linux"
  type        = string
}