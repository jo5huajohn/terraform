terraform {
  required_providers {
    system = {
      source = "neuspaces/system"
    }
  }
}

resource "system_folder" "journald_conf_d" {
  path  = "/etc/systemd/journald.conf.d"
  mode  = 755
  user  = "root"
  group = "root"
}

resource "system_file" "journald_volatile" {
  path    = "${system_folder.journald_conf_d.path}/volatile.conf"
  mode    = 644
  user    = "root"
  group   = "root"
  content = <<EOT
[Journal]
Storage=volatile
RuntimeMaxUse=64M
EOT
}

resource "system_systemd_unit" "journald" {
  name   = "systemd-journald"
  type   = "service"
  status = "started"

  restart_on = [
    system_file.journald_volatile.content
  ]
}
