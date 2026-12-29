# Контейнерные образы

Репозиторий содержит базовые Docker-образы ASP.NET Core, ASP.NET Core с LibreOffice, NGINX, Apache Kafka, Kafka UI, Keycloak и WireMock. Образы собираются и публикуются независимо: у каждого свой каталог, workflow, пакет GHCR и версия.

## Образы

| Образ | Назначение | GHCR |
| --- | --- | --- |
| ASP.NET | .NET 10 ASP.NET Core runtime, Alpine, ICU globalization, `fontconfig`, пользователь UID/GID `1101` | `ghcr.io/p0intnemo/aspnet` |
| ASP.NET Office | .NET 10 ASP.NET Core runtime, Ubuntu Noble, ICU globalization, LibreOffice `7.6.7.2`, пользователь UID/GID `1101` | `ghcr.io/p0intnemo/aspnet-office` |
| NGINX | NGINX из unprivileged upstream-образа, запуск без root, порт `8080` | `ghcr.io/p0intnemo/nginx` |
| Kafka | Apache Kafka `4.4.0`, собран из исходников на Alpine; `brotli-libs` `1.2.1-r0` | `ghcr.io/p0intnemo/kafka` |
| Kafka UI | Kafbat Kafka UI source, commit `8682d6d` (Spring Framework `7.1.0`) | `ghcr.io/p0intnemo/kafka-ui` |
| Keycloak | Keycloak `26.8.4`, production-команда `start` | `ghcr.io/p0intnemo/keycloak` |
| WireMock | WireMock `3.13.3`, standalone JAR собран из исходников на Alpine, Bouncy Castle `1.87` | `ghcr.io/p0intnemo/wiremock` |

### ASP.NET

Базовый runtime: `mcr.microsoft.com/dotnet/aspnet:10.0.16-alpine3.24`. При сборке устанавливаются доступные обновления Alpine, корневые сертификаты CA, `fontconfig` и ICU (`icu-data-full`, `icu-libs`); включена ICU globalization вместо invariant mode. Приложение запускается от пользователя с UID/GID `1101` в `/app`.

```bash
docker pull ghcr.io/p0intnemo/aspnet:10.0.16-alpine3.24
```

```dockerfile
FROM ghcr.io/p0intnemo/aspnet:10.0.16-alpine3.24

COPY --chown=1101:1101 publish/ /app/
ENTRYPOINT ["dotnet", "MyApp.dll"]
```

### ASP.NET с LibreOffice

Отдельный образ `aspnet-office` сохраняет .NET 10 runtime и пользователя UID/GID `1101`, основан на Ubuntu Noble, включает ICU globalization и LibreOffice `7.6.7.2`. Архив LibreOffice проверяется по SHA-256 при сборке.

```bash
docker pull ghcr.io/p0intnemo/aspnet-office:10.0.16-office-7.6.7.2
docker build -t aspnet-office:local -f images/aspnet-office/Dockerfile images/aspnet-office
```

Для конвертации документов запускайте `libreoffice --headless` или `soffice --headless`. LibreOffice `7.6.7.2` — архивная версия; upstream предупреждает, что старые версии не получают актуальные исправления безопасности и не рекомендует их для production.

### NGINX

Используется [NGINX Unprivileged](https://github.com/nginx/docker-nginx-unprivileged): NGINX работает от непривилегированного пользователя и слушает порт `8080`. В образ устанавливаются доступные обновления Alpine.

```bash
docker pull ghcr.io/p0intnemo/nginx:stable-alpine
```

Опубликуйте порт контейнера `8080`, например:

```bash
docker run --rm -p 8080:8080 ghcr.io/p0intnemo/nginx:stable-alpine
```

Для собственного сайта используйте этот образ как базовый и копируйте файлы в `/usr/share/nginx/html`. Если заменяете конфигурацию NGINX, оставьте порт `8080` и пути временных файлов и PID, заданные upstream-конфигурацией.

### Kafka

Kafka `4.4.0` собирается из исходников в Alpine builder-образе. При сборке Gradle принудительно использует `lz4-java 1.11.4` и `snappy-java 1.1.10.9`; runtime использует Alpine 3.24 и `brotli-libs 1.2.1-r0`, исправленный для CVE-2026-111497. При первом запуске контейнер форматирует KRaft storage; для постоянного кластера задайте `KAFKA_CLUSTER_ID` и подключите конфигурацию через `KAFKA_CONFIG_FILE`.

```bash
docker pull ghcr.io/p0intnemo/kafka:4.4.0
```

```bash
docker run --rm -p 9092:9092 ghcr.io/p0intnemo/kafka:4.4.0
```

### Kafka UI

Образ собирается из [исходного кода Kafbat Kafka UI](https://github.com/kafbat/kafka-ui/tree/8682d6d0d16cfdc7b0d94c4b44923e7866a24074). Этот upstream-коммит использует Spring Boot `4.2.0` и Spring Framework `7.1.0`, исправляющие CVE-2026-47890 и CVE-2026-47892; сборка также фиксирует `org.json:json` на версии `20260719` для CVE-2026-59171. Тег образа `1.5.1-secure`; веб-интерфейс доступен на порту `8080`.

```bash
docker pull ghcr.io/p0intnemo/kafka-ui:1.5.1-secure
```

Например, для кластера, доступного контейнеру по адресу `kafka:9092`:

```bash
docker run --rm -p 8080:8080 \
  -e DYNAMIC_CONFIG_ENABLED=true \
  -e KAFKA_CLUSTERS_0_NAME=local \
  -e KAFKA_CLUSTERS_0_BOOTSTRAPSERVERS=kafka:9092 \
  ghcr.io/p0intnemo/kafka-ui:1.5.1-secure
```

В PowerShell переносы строк можно заменить на обратный апостроф. Не публикуйте интерфейс в недоверенную сеть без настройки аутентификации и сетевого доступа.

### Keycloak

Образ основан на официальном `quay.io/keycloak/keycloak:26.8.4`; из Java trust store удалён `emSign Root CA - G1` для снижения риска CVE-2026-91403. Trivy помечает эту CVE как `will_not_fix`; удаление CA снижает риск, но не убирает пакетную находку. TLS-соединения с сертификатами, чья цепочка доверия зависит от этого CA, больше не будут доверенными. Команда по умолчанию — `start`, а не `start-dev`. Перед production-развертыванием настройте постоянную базу данных, hostname, TLS или доверенный reverse proxy согласно [руководству Keycloak](https://www.keycloak.org/server/containers).

```bash
docker pull ghcr.io/p0intnemo/keycloak:26.8.4
```

### WireMock

Standalone JAR WireMock `3.13.3` собирается из исходников в Alpine builder-образе. На этапе разрешения Gradle-зависимостей Bouncy Castle фиксируется на версии `1.87`, исправляющей CVE-2026-8763. Runtime основан на Alpine JRE и работает от непривилегированного пользователя.

```bash
docker pull ghcr.io/p0intnemo/wiremock:3.13.3
docker run --rm -p 8080:8080 ghcr.io/p0intnemo/wiremock:3.13.3
```

Каталоги `mappings` и `__files` можно подключить к `/home/wiremock`; аргументы WireMock передаются после имени образа.

## Сборка локально

```bash
docker build -t aspnet:local -f images/aspnet/Dockerfile images/aspnet
docker build -t aspnet-office:local -f images/aspnet-office/Dockerfile images/aspnet-office
docker build -t nginx:local -f images/nginx/Dockerfile images/nginx
docker build --build-arg KAFKA_VERSION=4.4.0 -t kafka:local -f images/kafka/Dockerfile images/kafka
docker build -t kafka-ui:local -f images/kafka-ui/Dockerfile images/kafka-ui
docker build -t keycloak:local -f images/keycloak/Dockerfile images/keycloak
docker build -t wiremock:local -f images/wiremock/Dockerfile images/wiremock
```

## Публикация и версии

GitHub Actions публикует каждый образ в отдельный пакет:

- ASP.NET: `ghcr.io/p0intnemo/aspnet`
- ASP.NET Office: `ghcr.io/p0intnemo/aspnet-office`
- NGINX: `ghcr.io/p0intnemo/nginx`
- Kafka: `ghcr.io/p0intnemo/kafka`
- Kafka UI: `ghcr.io/p0intnemo/kafka-ui`
- Keycloak: `ghcr.io/p0intnemo/keycloak`
- WireMock: `ghcr.io/p0intnemo/wiremock`

Изменения в каталоге образа запускают только его workflow при push в `main`/`multi-image` и при pull request в эти ветки. На pull request образ собирается локально, сканируется Trivy и не отправляется в GHCR. SARIF загружается для pull request из этого же репозитория; для PR из форков загрузка отчёта пропускается, так как GitHub не выдаёт им write-разрешение. Workflow также можно запустить вручную через **Actions**:

- ASP.NET — [`.github/workflows/publish-aspnet.yml`](.github/workflows/publish-aspnet.yml);
- ASP.NET Office — [`.github/workflows/publish-aspnet-office.yml`](.github/workflows/publish-aspnet-office.yml);
- NGINX — [`.github/workflows/publish-nginx.yml`](.github/workflows/publish-nginx.yml);
- Kafka — [`.github/workflows/publish-kafka.yml`](.github/workflows/publish-kafka.yml);
- Kafka UI — [`.github/workflows/publish-kafka-ui.yml`](.github/workflows/publish-kafka-ui.yml);
- Keycloak — [`.github/workflows/publish-keycloak.yml`](.github/workflows/publish-keycloak.yml);
- WireMock — [`.github/workflows/publish-wiremock.yml`](.github/workflows/publish-wiremock.yml).

Любой workflow также можно запустить вручную через **Actions**.

Push в `main` публикует функциональный тег образа, `latest` и `sha-<короткий-хеш>`. Для версионного релиза создайте и отправьте Git-тег с префиксом компонента:

```bash
git tag aspnet-v0.0.3
git push origin aspnet-v0.0.3

git tag aspnet-office-v0.0.1
git push origin aspnet-office-v0.0.1

git tag nginx-v0.0.1
git push origin nginx-v0.0.1

git tag kafka-v0.0.1
git push origin kafka-v0.0.1

git tag kafka-ui-v0.0.1
git push origin kafka-ui-v0.0.1

git tag keycloak-v0.0.1
git push origin keycloak-v0.0.1

git tag wiremock-v0.0.1
git push origin wiremock-v0.0.1
```

Релиз публикует теги версии и `major.minor` в соответствующий пакет. Функциональные теги: `10-alpine3.24`, `10-office-7.6.7.2`, `stable-alpine`, `4.4.0`, `1.5.1-secure`, `26.8.4` и `3.13.3`. Для скачивания без авторизации установите видимость каждого GHCR-пакета в **Public**.

Ранее публиковавшийся пакет `ghcr.io/p0intnemo/base-images` не обновляется новой схемой; обновите ссылки потребителей на пакет нужного образа.

После публикации каждый образ сканируется Trivy на уязвимости ОС и библиотек уровней **High** и **Critical**. SARIF-отчёты загружаются в **Security → Code scanning** отдельно для каждого образа. Обнаружение уязвимости завершает workflow с ошибкой, но сканирование выполняется после push и не отменяет уже опубликованный образ.
