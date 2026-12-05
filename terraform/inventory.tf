resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"

  file_permission      = "0644"
  directory_permission = "0755"

  content = templatefile("${path.module}/inventory.ini.tftpl", {
    web_private_ip        = module.web_server.private_ip
    monitoring_private_ip = module.monitoring_server.private_ip
  })
}