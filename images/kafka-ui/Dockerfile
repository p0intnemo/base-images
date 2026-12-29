# syntax=docker/dockerfile:1

ARG KAFKA_UI_COMMIT=8682d6d0d16cfdc7b0d94c4b44923e7866a24074

FROM eclipse-temurin:25-jdk AS build

ARG KAFKA_UI_COMMIT

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

COPY dependency-resolution.gradle /tmp/dependency-resolution.gradle

RUN git init \
    && git remote add origin https://github.com/kafbat/kafka-ui.git \
    && git fetch --depth 1 origin "${KAFKA_UI_COMMIT}" \
    && git checkout --detach FETCH_HEAD \
    && test "$(git rev-parse HEAD)" = "${KAFKA_UI_COMMIT}" \
    && printf '\ndistributionSha256Sum=df67a32e86e3276d011735facb1535f64d0d88df84fa87521e90becc2d735444\n' \
        >> gradle/wrapper/gradle-wrapper.properties \
    && ./gradlew --no-daemon --no-configuration-cache \
        -I /tmp/dependency-resolution.gradle :api:bootJar -Prelease=true

FROM eclipse-temurin:25-jre-alpine

RUN apk upgrade --no-cache \
    && apk add --no-cache ca-certificates gcompat tzdata \
    && addgroup -S -g 10001 kafkaui \
    && adduser -S -D -H -u 10001 -G kafkaui kafkaui

WORKDIR /

COPY --from=build /src/api/build/libs/api-0.0.1-SNAPSHOT.jar /app.jar

ENV JAVA_OPTS=""

EXPOSE 8080

USER 10001:10001

CMD ["sh", "-c", "exec java --add-opens java.rmi/javax.rmi.ssl=ALL-UNNAMED $JAVA_OPTS -jar /app.jar"]
