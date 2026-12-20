variable "zone" {
  type        = string
  default     = "ru-central1-d"
  description = "Зона размещения подсети и виртуальной машины."
}

locals {
  folder_id     = "b1g89mg43hf71sqjrguc"
  zone          = var.zone
  prefix        = "vvot05-cw02"
  dns_zone_name = "vvot05"
  domain        = "files.${local.dns_zone_name}.itiscl.ru"
  pub-key       = "~/.ssh/id_rsa.pub"
  subnet_cidr   = "10.5.2.0/24"
}
