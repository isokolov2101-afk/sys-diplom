resource "yandex_compute_snapshot_schedule" "daily_snapshots" {
  name        = "diploma-daily-snapshots"
  description = "Daily backup for all diploma VMs with 7 days retention"

  schedule_policy {
    expression = "0 3 * * *"
  }

  retention_period = "168h"

  snapshot_spec {
    description = "Daily automated snapshot"
  }

  disk_ids = [
    yandex_compute_instance.bastion.boot_disk[0].disk_id,
    yandex_compute_instance.web_1.boot_disk[0].disk_id,
    yandex_compute_instance.web_2.boot_disk[0].disk_id,
    yandex_compute_instance.zabbix.boot_disk[0].disk_id,
    yandex_compute_instance.elastic.boot_disk[0].disk_id,
    yandex_compute_instance.kibana.boot_disk[0].disk_id,
  ]
}
