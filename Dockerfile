
# syntax=docker/dockerfile:1

FROM mcr.microsoft.com/dotnet/aspnet:10.0.15-alpine3.24

USER root

# CA certificates and update-ca-certificates
RUN apk add --no-cache ca-certificates

# Dedicated application user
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
