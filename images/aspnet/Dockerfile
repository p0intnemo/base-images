# syntax=docker/dockerfile:1

ARG DOTNET_VERSION=10.0.15

FROM mcr.microsoft.com/dotnet/aspnet:${DOTNET_VERSION}-alpine3.24

USER root

RUN apk upgrade --no-cache \
    && apk add --no-cache ca-certificates fontconfig

RUN addgroup -S -g 1101 appgroup \
    && adduser -S -D -H \
        -u 1101 \
        -G appgroup \
        -s /bin/sh \
        appuser

WORKDIR /app

ENV ASPNETCORE_HTTP_PORTS=8080

EXPOSE 8080

USER 1101:1101

ENTRYPOINT ["dotnet"]
