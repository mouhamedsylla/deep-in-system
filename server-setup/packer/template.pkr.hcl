packer {
  required_plugins {
    virtualbox = {
      version = "~> 1"
      source  = "github.com/hashicorp/virtualbox"
    }

    vagrant = {
      version = "~> 1"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

variable "username" {
  type    = string
  default = "ahmed"
}

source "virtualbox-iso" "ubuntu-server" {
  vm_name      = "mouhamsylla-vm"
  iso_url      = "file:///home/ahmed/ubuntu-24.04.2-live-server-amd64.iso"
  iso_checksum = "sha256:d6dab0c3a657988501b4bd76f1297c053df710e06e0c3aece60dead24f270b4d"


  memory        = 2048
  cpus          = 2
  disk_size     = 30720 # 30 Go
  guest_os_type = "Ubuntu_64"

  boot_command = [
    "c<wait>",
    "linux /casper/vmlinuz --- autoinstall ds='nocloud-net;s=http://{{.HTTPIP}}:{{.HTTPPort}}/'<enter><wait>",
    "initrd /casper/initrd<enter><wait>",
    "boot<enter>"
  ]

  http_directory = "http"

  ssh_username = "ahmed"
  ssh_private_key_file = "~/.ssh/id_rsa"
  ssh_timeout  = "30m"

  shutdown_command = "sudo shutdown -P now"
}

build {
  sources = ["source.virtualbox-iso.ubuntu-server"]
  
  post-processor "vagrant" {
    output = "builds/mouhamsylla-vm.box"
  }
}
