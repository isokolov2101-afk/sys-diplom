# 1. Target Group (включает две веб-ВМ)
resource "yandex_alb_target_group" "web_target_group" {
  name = "diploma-web-tg"

  target {
    subnet_id  = yandex_vpc_subnet.private_a.id
    ip_address = yandex_compute_instance.web_1.network_interface.0.ip_address
  }

  target {
    subnet_id  = yandex_vpc_subnet.private_d.id
    ip_address = yandex_compute_instance.web_2.network_interface.0.ip_address
  }
}

# 2. Backend Group с проверкой состояния (Healthcheck на / и порт 80)
resource "yandex_alb_backend_group" "web_backend_group" {
  name = "diploma-web-bg"

  http_backend {
    name             = "web-http-backend"
    weight           = 1
    port             = 80
    target_group_ids = [yandex_alb_target_group.web_target_group.id]

    healthcheck {
      timeout             = "3s"
      interval            = "2s"
      healthy_threshold   = 2
      unhealthy_threshold = 3

      http_healthcheck {
        path = "/"
      }
    }
  }
}

# 3. HTTP Router (маршрут / на созданную Backend Group)
resource "yandex_alb_http_router" "web_router" {
  name = "diploma-http-router"
}

resource "yandex_alb_virtual_host" "web_virtual_host" {
  name           = "diploma-virtual-host"
  http_router_id = yandex_alb_http_router.web_router.id

  route {
    name = "root-route"
    http_route {
      http_match {
        path {
          prefix = "/"
        }
      }
      http_route_action {
        backend_group_id = yandex_alb_backend_group.web_backend_group.id
        timeout          = "3s"
      }
    }
  }
}

# 4. Application Load Balancer (Listener тип auto, порт 80)
resource "yandex_alb_load_balancer" "diploma_alb" {
  name               = "diploma-alb"
  network_id         = yandex_vpc_network.diploma_vpc.id
  security_group_ids = [yandex_vpc_security_group.alb_sg.id]

  allocation_policy {
    location {
      zone_id   = "ru-central1-a"
      subnet_id = yandex_vpc_subnet.public_a.id
    }

    location {
      zone_id   = "ru-central1-d"
      subnet_id = yandex_vpc_subnet.public_d.id
    }
  }

  listener {
    name = "http-listener"
    endpoint {
      address {
        external_ipv4_address {}
      }
      ports = [80]
    }
    http {
      handler {
        http_router_id = yandex_alb_http_router.web_router.id
      }
    }
  }
}