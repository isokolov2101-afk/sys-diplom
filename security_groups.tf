resource "yandex_vpc_security_group" "bastion_sg" {
  name       = "bastion-sg"
  network_id = yandex_vpc_network.diploma_vpc.id

  ingress {
    protocol       = "TCP"
    description    = "SSH from Internet"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "alb_sg" {
  name       = "alb-sg"
  network_id = yandex_vpc_network.diploma_vpc.id

  ingress {
    protocol       = "TCP"
    description    = "HTTP from Internet"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }

  ingress {
    protocol          = "ANY"
    description       = "ALB Healthchecks"
    predefined_target = "loadbalancer_healthchecks"
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "web_sg" {
  name       = "web-sg"
  network_id = yandex_vpc_network.diploma_vpc.id

  ingress {
    protocol       = "TCP"
    description    = "HTTP from ALB subnets"
    v4_cidr_blocks = ["10.10.1.0/24", "10.10.2.0/24"]
    port           = 80
  }

  ingress {
    protocol          = "TCP"
    description       = "Healthchecks from ALB"
    predefined_target = "loadbalancer_healthchecks"
    port              = 80
  }

  ingress {
    protocol       = "TCP"
    description    = "SSH from Bastion subnet"
    v4_cidr_blocks = ["10.10.1.0/24"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix Agent from Zabbix subnet"
    v4_cidr_blocks = ["10.10.1.0/24"]
    port           = 10050
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "zabbix_sg" {
  name       = "zabbix-sg"
  network_id = yandex_vpc_network.diploma_vpc.id

  ingress {
    protocol       = "TCP"
    description    = "Zabbix Web UI"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix Web UI (alt port)"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 8080
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix Trapper/Active checks from VPC"
    v4_cidr_blocks = ["10.10.0.0/16", "10.20.0.0/16"]
    port           = 10051
  }

  ingress {
    protocol       = "TCP"
    description    = "SSH from Bastion subnet"
    v4_cidr_blocks = ["10.10.1.0/24"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix Agent"
    v4_cidr_blocks = ["10.10.0.0/16", "10.20.0.0/16"]
    port           = 10050
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "elastic_sg" {
  name       = "elastic-sg"
  network_id = yandex_vpc_network.diploma_vpc.id

  ingress {
    protocol       = "TCP"
    description    = "Elasticsearch API from VPC (Kibana & Filebeat)"
    v4_cidr_blocks = ["10.10.0.0/16", "10.20.0.0/16"]
    port           = 9200
  }

  ingress {
    protocol       = "TCP"
    description    = "SSH from Bastion subnet"
    v4_cidr_blocks = ["10.10.1.0/24"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix Agent"
    v4_cidr_blocks = ["10.10.1.0/24"]
    port           = 10050
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "kibana_sg" {
  name       = "kibana-sg"
  network_id = yandex_vpc_network.diploma_vpc.id

  ingress {
    protocol       = "TCP"
    description    = "Kibana Web UI"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 5601
  }

  ingress {
    protocol       = "TCP"
    description    = "SSH from Bastion subnet"
    v4_cidr_blocks = ["10.10.1.0/24"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix Agent"
    v4_cidr_blocks = ["10.10.1.0/24"]
    port           = 10050
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
