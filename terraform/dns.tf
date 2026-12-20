data "yandex_dns_zone" "student" {
  folder_id = local.folder_id
  name      = local.dns_zone_name
}

resource "yandex_dns_recordset" "files" {
  zone_id = data.yandex_dns_zone.student.id
  name    = "${local.domain}."
  type    = "A"
  ttl     = 600
  data    = [local.public_ip]

  lifecycle {
    precondition {
      condition     = data.yandex_dns_zone.student.public && data.yandex_dns_zone.student.zone == "${local.dns_zone_name}.itiscl.ru."
      error_message = "Проверьте имя и видимость DNS-зоны студента."
    }
  }
}
