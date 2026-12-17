# OpenStack API reverse proxy

Публикация API и консолей приватного OpenStack в интернет под одним доменным именем и
доверенным TLS-сертификатом, без изменения endpoint-адресов внутри самого облака.

## Зачем

Управляющий контур OpenStack живёт во внутренней сети и отдаёт в каталоге Keystone и в телах
ответов внутренний адрес. Внешние клиенты (CLI, Terraform, SDK) получают эти адреса и не могут
по ним ходить. Прокси решает это на границе:

- на каждый сервис слушает его штатный порт с TLS и проксирует на внутренний VIP;
- через `sub_filter` переписывает внутренний адрес на публичное имя в каталоге сервисов и в
  ссылках (`sub_filter_types *`, потому что API отвечает JSON);
- для загрузки образов и томов отключает буферизацию тела запроса и снимает лимит размера;
- для консоли ВМ пробрасывает WebSocket.

## Сервисы и порты

| Порт | Сервис |
| --- | --- |
| 443 | Horizon |
| 5000, 35357 | Keystone (Identity) |
| 8774 | Nova |
| 8778 | Placement |
| 9696 | Neutron |
| 8776 | Cinder |
| 9292 | Glance |
| 8004 | Heat |
| 8000 | Heat CloudFormation |
| 9876 | Octavia (Load Balancer) |
| 9311 | Barbican (Key Manager) |
| 8041 | Gnocchi (Metric) |
| 6090 | Консоль ВМ |

## Настройка

В конфигурации стоят заглушки, замените их на свои значения:

- `openstack.example.com` — публичное имя;
- `192.0.2.10` — внутренний VIP API OpenStack.

```sh
sed -i 's/openstack.example.com/os.mycloud.tld/g; s/192\.0\.2\.10/10.0.0.5/g' default.conf docker-compose.yml
```

Сертификаты монтируются в `/etc/nginx/certs` (`<имя>.crt`, `.key`, `.chain.pem`, `.dhparam.pem`).
Переменные `VIRTUAL_HOST` и `LETSENCRYPT_HOST` в `docker-compose.yml` рассчитаны на связку
[nginx-proxy](https://github.com/nginx-proxy/nginx-proxy) + acme-companion, которая выпускает
сертификат и кладёт его в тот же каталог.

## Запуск

```sh
docker compose build
docker compose up -d
```

## Ограничения

- Проверка сертификата внутреннего VIP отключена (поведение nginx по умолчанию). Для строгой
  схемы задайте `proxy_ssl_trusted_certificate` и `proxy_ssl_verify on`.
- Конфигурация снята с рабочей инсталляции VMware Integrated OpenStack 7; набор сервисов и
  портов в другой сборке может отличаться.
