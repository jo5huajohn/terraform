terraform {
  required_providers {
    system = {
      source = "neuspaces/system"
    }
  }
}

variable "pool" {
  description = "Name of the ZFS pool to scrub"
  type        = string
}

resource "system_file" "zpool_scrub_service" {
  path    = "/etc/systemd/system/zpool-scrub.service"
  mode    = 644
  user    = "root"
  group   = "root"
  content = <<EOT
[Unit]
Description=ZFS Pool Scrub

[Service]
Type=oneshot
ExecStart=/usr/sbin/zpool scrub ${var.pool}
EOT
}

resource "system_file" "zpool_scrub_timer" {
  path    = "/etc/systemd/system/zpool-scrub.timer"
  mode    = 644
  user    = "root"
  group   = "root"
  content = <<EOT
[Unit]
Description=Weekly ZFS Pool Scrub

[Timer]
OnCalendar=Sun *-*-* 02:00:00
Persistent=true

[Install]
WantedBy=timers.target
EOT
}

resource "system_systemd_unit" "zpool_scrub" {
  name    = "zpool-scrub"
  type    = "timer"
  enabled = true
  status  = "started"

  depends_on = [
    system_file.zpool_scrub_service,
    system_file.zpool_scrub_timer
  ]
}
