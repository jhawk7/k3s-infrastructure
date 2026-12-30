variable "prom_external_ip" {
  type      = string
  sensitive = true
}

variable "pushgateway_external_ip" {
  type      = string
  sensitive = true  
}

variable "node5_ip" {
  type      = string
  sensitive = true
}

variable "node6_ip" {
  type      = string
  sensitive = true
}

variable "vnode_ip" {
  type      = string
  sensitive = true
}

variable "znas_ip" {
  type      = string
  sensitive = true
}

variable "gpu_host_ip" {
  type      = string
  sensitive = true
}