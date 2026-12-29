# syntax=docker/dockerfile:1

FROM quay.io/keycloak/keycloak:26.8.4

USER root

RUN keytool -delete -cacerts -storepass changeit -alias emsignrootca-g1

USER 1000

ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
CMD ["start"]
