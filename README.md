# Контейнерные образы

Репозиторий содержит базовые Docker-образы ASP.NET Core и NGINX. Образы собираются и публикуются независимо: у каждого свой каталог, workflow, пакет GHCR и версия.

## Образы

| Образ | Назначение | GHCR |
| --- | --- | --- |
| ASP.NET | .NET 10 ASP.NET Core runtime, Alpine, `fontconfig`, пользователь UID/GID `1101` | `ghcr.io/p0intnemo/aspnet` |
| NGINX | NGINX из unprivileged upstream-образа, запуск без root, порт `8080` | `ghcr.io/p0intnemo/nginx` |

### ASP.NET

Базовый runtime: `mcr.microsoft.com/dotnet/aspnet:10.0.15-alpine3.24`. При сборке устанавливаются доступные обновления Alpine, корневые сертификаты CA и `fontconfig`. Приложение запускается от пользователя с UID/GID `1101` в `/app`.

```bash
docker pull ghcr.io/p0intnemo/aspnet:10-alpine3.24
```

```dockerfile
FROM ghcr.io/p0intnemo/aspnet:10-alpine3.24

COPY --chown=1101:1101 publish/ /app/
ENTRYPOINT ["dotnet", "MyApp.dll"]
```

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

## Сборка локально

```bash
docker build -t aspnet:local -f images/aspnet/Dockerfile images/aspnet
docker build -t nginx:local -f images/nginx/Dockerfile images/nginx
```

## Публикация и версии

GitHub Actions публикует каждый образ в отдельный пакет:

- ASP.NET: `ghcr.io/p0intnemo/aspnet`
- NGINX: `ghcr.io/p0intnemo/nginx`

Изменения в `images/aspnet/` запускают только [workflow ASP.NET](.github/workflows/publish-aspnet.yml), изменения в `images/nginx/` — только [workflow NGINX](.github/workflows/publish-nginx.yml). Оба workflow также можно запустить вручную через **Actions**.

Push в `main` публикует функциональный тег (`10-alpine3.24` или `stable-alpine`), `latest` и `sha-<короткий-хеш>`. Для версионного релиза создайте и отправьте Git-тег с префиксом компонента:

```bash
git tag aspnet-v0.0.3
git push origin aspnet-v0.0.3

git tag nginx-v0.0.1
git push origin nginx-v0.0.1
```

Релиз публикует теги версии (`0.0.3`) и `major.minor` (`0.0`) в соответствующий пакет. Для скачивания без авторизации установите видимость каждого GHCR-пакета в **Public**.

Ранее публиковавшийся пакет `ghcr.io/p0intnemo/base-images` не обновляется новой схемой; обновите ссылки потребителей на пакет нужного образа.

После публикации каждый образ сканируется Trivy на уязвимости ОС и библиотек уровней **High** и **Critical**. SARIF-отчёты загружаются в **Security → Code scanning** отдельно для ASP.NET и NGINX. Обнаружение уязвимости завершает workflow с ошибкой, но сканирование выполняется после push и не отменяет уже опубликованный образ.
