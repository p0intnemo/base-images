# syntax=docker/dockerfile:1

ARG DOTNET_VERSION=10.0.16

FROM mcr.microsoft.com/dotnet/aspnet:${DOTNET_VERSION}-alpine3.24

USER root

RUN apk upgrade --no-cache \
    && apk add --no-cache \
        'busybox>=1.37.0-r35' \
        'busybox-binsh>=1.37.0-r35' \
        'ssl_client>=1.37.0-r35' \
        ca-certificates fontconfig icu-data-full icu-libs

RUN addgroup -S -g 1101 appgroup \
    && adduser -S -D -H \
        -u 1101 \
        -G appgroup \
        -s /bin/sh \
        appuser

WORKDIR /app

ENV ASPNETCORE_HTTP_PORTS=8080
ENV DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false

EXPOSE 8080

USER 1101:1101

ENTRYPOINT ["dotnet"]
