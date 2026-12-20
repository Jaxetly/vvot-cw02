resource "yandex_vpc_network" "nextcloud" {
  name = "${local.prefix}-network"
}

resource "yandex_vpc_subnet" "nextcloud" {
  name           = "${local.prefix}-subnet"
  zone           = local.zone
  network_id     = yandex_vpc_network.nextcloud.id
  v4_cidr_blocks = [local.subnet_cidr]
}

resource "yandex_vpc_security_group" "nextcloud" {
  name       = "${local.prefix}-sg"
  network_id = yandex_vpc_network.nextcloud.id

  ingress {
    description    = "SSH"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "HTTP"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
