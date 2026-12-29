# syntax=docker/dockerfile:1

ARG KAFKA_VERSION=4.4.0

FROM alpine:3.24 AS build

ARG KAFKA_VERSION

RUN apk add --no-cache bash ca-certificates curl git openjdk17-jdk

WORKDIR /src

COPY dependency-resolution.gradle /tmp/dependency-resolution.gradle

RUN git clone --depth 1 --branch "${KAFKA_VERSION}" https://github.com/apache/kafka.git . \
	&& ./gradlew --no-daemon -Dorg.gradle.parallel=false \
		-I /tmp/dependency-resolution.gradle releaseTarGz -x test

FROM alpine:3.24

ARG KAFKA_VERSION

RUN apk upgrade --no-cache \
	&& apk add --no-cache \
	'busybox>=1.37.0-r35' \
	'busybox-binsh>=1.37.0-r35' \
	'ssl_client>=1.37.0-r35' \
	bash brotli-libs ca-certificates openjdk17-jre-headless \
	&& addgroup -S -g 10001 kafka \
	&& adduser -S -D -H -u 10001 -G kafka kafka

COPY --from=build "/src/core/build/distributions/kafka_2.13-${KAFKA_VERSION}.tgz" /tmp/kafka.tgz
COPY entrypoint.sh /opt/kafka-entrypoint.sh

RUN tar -xzf /tmp/kafka.tgz -C /opt \
	&& mv "/opt/kafka_2.13-${KAFKA_VERSION}" /opt/kafka \
	&& rm /tmp/kafka.tgz \
	&& mkdir -p /var/lib/kafka/data \
	&& chown -R kafka:kafka /opt/kafka /var/lib/kafka

COPY server.properties /opt/kafka/config/server.properties

RUN chown kafka:kafka /opt/kafka/config/server.properties

ENV PATH="/opt/kafka/bin:${PATH}"

WORKDIR /opt/kafka

EXPOSE 9092 9093

USER 10001:10001

ENTRYPOINT ["/bin/sh", "/opt/kafka-entrypoint.sh"]
