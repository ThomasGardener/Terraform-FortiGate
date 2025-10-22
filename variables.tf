variable "accept" {
  type    = bool
  default = true
}

variable "publisher" {
  type    = string
  default = "fortinet"
}

variable "fgtoffer" {
  type    = string
  default = "fortinet_fortigate-vm_v5"
}

variable "fgtsku" {
  type = map(map(string))
  default = {
    x86_64 = {
      payg = "fortinet_fg-vm"
      byol = "fortinet_fg-vm-byol"
    }
  }
}

variable "arch" {
  type    = string
  default = "x86_64"
}

variable "license_type" {
  type    = string
  default = "payg"
}

variable "vm_size" {
  type        = string
  default     = "Standard_DS1_v2"
}