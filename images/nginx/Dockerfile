# syntax=docker/dockerfile:1

FROM nginx/nginx-unprivileged:stable-alpine

USER root

RUN apk upgrade --no-cache

USER 101

EXPOSE 8080
