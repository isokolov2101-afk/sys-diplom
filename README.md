# Дипломный проект по профессии «Системный администратор»

Автоматизированное развертывание отказоустойчивой веб-инфраструктуры с системами мониторинга (Zabbix) и централизованного сбора логов (ELK Stack) в Yandex Cloud с использованием **Terraform** и **Ansible**.

---

## 1. Доступ к развернутым сервисам

* **Веб-приложение (Application Load Balancer):** http://51.250.73.227
* **Система мониторинга Zabbix:** http://89.169.149.208
  * **Логин:** `Admin`
  * **Пароль:** `zabbix`
* **Система визуализации логов Kibana:** http://153.51.185.53:5601
  * **Индекс логов:** `nginx-logs-*` 
* **Bastion-хост (SSH):** `51.250.78.169`

---

## 2. Архитектура инфраструктуры

Инфраструктура развернута в облаке **Yandex Cloud** в двух зонах доступности (`ru-central1-a` и `ru-central1-d`) для обеспечения отказоустойчивости:

* **Сеть (VPC):** 2 публичные подсети (`10.10.1.0/24`, `10.20.1.0/24`) и 2 приватные подсети (`10.10.2.0/24`, `10.20.2.0/24`), объединенные таблицей маршрутизации через **NAT-шлюз** для безопасного выхода приватных узлов в интернет за обновлениями.
* **Балансировка нагрузки:** **Application Load Balancer (ALB)** распределяет входящий HTTP-трафик (порт `80`) между двумя веб-серверами в разных зонах доступности.
* **Веб-серверы (`web-1`, `web-2`):** размещены в приватных подсетях без публичных IP-адресов; обслуживают статический сайт на **Nginx** с отображением FQDN текущего сервера и отправляют логи через **Filebeat** (Docker).
* **Безопасность и доступ:** вход по SSH на внутренние узлы организован через **Bastion-хост** с пробросом SSH-агента (`ssh -A`). Для каждого типа ресурсов настроены изолированные **Security Groups**.
* **Мониторинг (`zabbix`):** сервер **Zabbix** (PostgreSQL + Server + Web UI в Docker) и **Zabbix Agent** на всех узлах. Настроен дашборд по методологии **USE (Utilization, Saturation, Errors)**. 
* **Сбор и анализ логов (`elastic`, `kibana`):** **Elasticsearch** (в приватной подсети) принимает логи `access.log` и `error.log` от Filebeat; **Kibana** предоставляет веб-интерфейс для поиска и анализа.
* **Резервное копирование:** настроено ежедневное автоматическое создание снимков (snapshots) загрузочных дисков всех ВМ со сроком хранения **7 дней** (`168h`).

---

## 3.  Сетевая схема

Сетевая схема созданной архитектуры:
![Network scheme](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/Network%20scheme.png)

---

## 4. Структура репозитория

```text
.
├── alb.tf              # Application Load Balancer, Target Group, Backend Group, HTTP Router
├── cloud-init.yml      # Инициализация пользователей и SSH-ключей при создании ВМ
├── compute.tf          # Виртуальные машины (bastion, web-1, web-2, zabbix, elastic, kibana)
├── network.tf          # VPC, подсети в двух зонах доступности, NAT-шлюз и маршрутизация
├── providers.tf        # Конфигурация провайдера Yandex Cloud
├── security_groups.tf  # Группы безопасности (правила фильтрации трафика)
├── snapshots.tf        # Расписание ежедневного резервного копирования дисков
├── variables.tf        # Входные переменные проекта
├── README.md           # Документация проекта
└── ansible/            # Конфигурация и автоматизация настройки серверов
    ├── inventory.ini   # Инвентарь с использованием внутренних FQDN (.ru-central1.internal)
    ├── site.yml        # Основной playbook (Zabbix Agent, Nginx, Filebeat, ELK, Zabbix Server)
    └── files/
        └── filebeat.yml # Конфигурация сбора логов Nginx для отправки в Elasticsearch
```

---

## 5. Результаты проверки и скриншоты

1. **Создание инфраструктуры через terraform (`terraform apply`):**
   ![terraform apply](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/terraform%20apply.png)

2. **Проверка работы сайта через балансировщик (`curl -v http://51.250.73.227:80`):**
   ![curl ALB](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/curl%20alb.png)

3. **Успешное выполнение Ansible Playbook (`failed=0`):**
   ![Ansible Playbook](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/ansible-playbook.png)

4. **Мониторинг инфраструктуры в Zabbix (дашборд USE с порогами):**
   ![Zabbix hosts availability](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/Zabbix%20hosts%20availability.png)
   ![Zabbix USE CPU](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/Zabbix%20USE%20CPU.png)
   ![Zabbix USE RAM](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/Zabbix%20USE%20RAM.png)
   ![Zabbix USE Disks](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/Zabbix%20USE%20Disks.png)
   ![Zabbix USE Network](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/Zabbix%20USE%20Network.png)
   ![Zabbix USE web](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/Zabbix%20USE%20web.png)

5. **Логи веб-серверов в Kibana Discover:**
   ![Kibana Discover](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/Kibana%20Discover.png)

6. **Расписание резервного копирования дисков в Yandex Cloud:**
   ![Snapshot](https://github.com/isokolov2101-afk/sys-diplom/blob/main/screenshots/YC%20snapshoots.png)
