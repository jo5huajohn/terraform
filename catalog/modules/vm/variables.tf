variable "node_name" {
  description = "Name of the Proxmox node to provision the virtual machine."
  type        = string
}

variable "name" {
  description = "Name of the virtual machine."
  type        = string
}

variable "on_boot" {
  description = "Start on boot."
  type        = bool
  default     = true
}

variable "stop_on_destroy" {
  description = "Stop virtual machine on destroy."
  type        = bool
  default     = true
}

variable "cpu_type" {
  description = "Architecture of the CPU"
  type        = string
  default     = "x86-64-v2-AES"
}

variable "tags" {
  description = "Tags to assign to the container."
  type        = list(string)
  default     = []
}

variable "cores" {
  description = "Number of CPU cores."
  type        = number
  default     = 1
}

variable "memory" {
  description = "Amount of dedicated memory in MiB."
  type        = number
  default     = 1024
}

variable "disk_storage" {
  description = "Storage location for the container disk."
  type        = string
  default     = "local-lvm"
}

variable "image_id" {
  description = "ID of the image to create the OS disk from. Null only for an imported VM that already has one."
  type        = string
}

variable "disk_interface" {
  description = "Disk interface."
  type        = string
}

variable "iothread" {
  description = "Iothread"
  type        = bool
  default     = true
}

variable "network_bridge" {
  description = "Name of the network bridge to use for the virtual machine."
  type        = string
}

variable "discard" {
  description = "Whether to pass discard/trim requests to the underlying storage (on or ignore)."
  type        = string
  default     = "on"

  validation {
    condition     = contains(["on", "ignore"], var.discard)
    error_message = "discard must be \"on\" or \"ignore\"."
  }
}

variable "disk_size" {
  description = "The disk size in gigabytes."
  type        = number
}

variable "ssd" {
  description = "Whether to use ssd for this disk drive."
  type        = bool
}

variable "os_type" {
  description = "Guest OS type. Null leaves it unset."
  type        = string
  default     = "l26"
}

variable "pre_enrolled_keys" {
  description = "Enroll the default Secure Boot keys."
  type        = bool
  default     = true
}

variable "user_data_file_id" {
  description = "ID of a user data file already on Proxmox. Replaces cloud-config.yml, so it must create the aniseed user itself."
  type        = string
  default     = null
}

variable "meta_data_file_id" {
  description = "ID of a metadata file already on Proxmox. Replaces the default, which sets the hostname to the VM name. An empty string means no metadata file."
  type        = string
  default     = null
}

variable "data_disks" {
  description = "Extra disks, keyed by interface (e.g. scsi1). Size is in gigabytes."
  type = map(object({
    datastore_id = string
    size         = number
    iothread     = optional(bool, true)
    discard      = optional(string, "on")
    ssd          = optional(bool, false)
  }))
  default = {}
}

variable "pci_devices" {
  description = "Host PCI devices to pass through, keyed by slot (e.g. hostpci0). Setting an ID may need root@pam."
  type = map(object({
    id     = string
    pcie   = optional(bool, true)
    rombar = optional(bool, true)
    xvga   = optional(bool, false)
  }))
  default = {}
}

variable "serial_console" {
  description = "Add a serial console."
  type        = bool
  default     = false
}
