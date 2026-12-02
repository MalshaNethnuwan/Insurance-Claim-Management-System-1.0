variable "ssh_public_key" {
  description = "Public SSH key for the azureuser account on the VM"
  type        = string
}

variable "location" {
  description = "Azure region. Change this if your subscription does not allow the region."
  type        = string
  default     = "koreacentral"
}

variable "vm_size" {
  description = "VM size. Standard_B2s = 2 vCPU, 4 GB RAM (enough for Postgres + Spring Boot + Nginx)."
  type        = string
  default     = "Standard_B2ls_v2"
}
