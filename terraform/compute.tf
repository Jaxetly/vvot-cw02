data "yandex_compute_image" "ubuntu" {
  family    = "ubuntu-2404-lts"
  folder_id = "standard-images"
}

resource "yandex_compute_instance" "nextcloud" {
  name        = "${local.prefix}-vm"
  platform_id = "standard-v3"
  zone        = local.zone

  resources {
    cores         = 4
    core_fraction = 100
    memory        = 8
  }

  scheduling_policy {
    preemptible = true
  }

  boot_disk {
    auto_delete = true
    initialize_params {
      name     = "${local.prefix}-boot"
      image_id = data.yandex_compute_image.ubuntu.id
      type     = "network-ssd"
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.nextcloud.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.nextcloud.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${trimspace(file(pathexpand(local.pub-key)))}"
  }
}

locals {
  public_ip = yandex_compute_instance.nextcloud.network_interface[0].nat_ip_address
}
