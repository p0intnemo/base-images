# syntax=docker/dockerfile:1

FROM eclipse-temurin:11-jdk-alpine AS build

ARG WIREMOCK_VERSION=3.13.3

RUN apk add --no-cache ca-certificates git

WORKDIR /src

RUN git clone --depth 1 --branch "${WIREMOCK_VERSION}" https://github.com/wiremock/wiremock.git .

COPY dependency-resolution.gradle /tmp/dependency-resolution.gradle

RUN ./gradlew --no-daemon \
        -I /tmp/dependency-resolution.gradle \
    shadowJar

FROM eclipse-temurin:11-jre-alpine

RUN apk upgrade --no-cache \
    && apk add --no-cache \
        'busybox>=1.37.0-r35' \
        'busybox-binsh>=1.37.0-r35' \
        'ssl_client>=1.37.0-r35' \
        'sqlite-libs>=3.54.1-r1' \
        ca-certificates \
    && addgroup -S wiremock \
    && adduser -S -D -H -u 10001 -G wiremock wiremock \
    && mkdir -p /home/wiremock \
    && chown wiremock:wiremock /home/wiremock

WORKDIR /home/wiremock

COPY --from=build /src/build/libs/wiremock.jar /wiremock.jar

EXPOSE 8080

USER 10001:10001

ENTRYPOINT ["java", "-jar", "/wiremock.jar"]