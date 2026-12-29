# syntax=docker/dockerfile:1

ARG DOTNET_VERSION=10.0.16
ARG LIBREOFFICE_SHA256=5fbd379bd9cedb037fa00b6e7e830619bff503a9451bc321e2b4e8d646081920

FROM ubuntu:noble AS libreoffice-download

ARG LIBREOFFICE_SHA256

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && curl -fsSLo /tmp/libreoffice.tar.gz \
        https://downloadarchive.documentfoundation.org/libreoffice/old/7.6.7.2/deb/x86_64/LibreOffice_7.6.7.2_Linux_x86-64_deb.tar.gz \
    && echo "${LIBREOFFICE_SHA256}  /tmp/libreoffice.tar.gz" | sha256sum -c - \
    && mkdir /tmp/libreoffice \
    && tar -xzf /tmp/libreoffice.tar.gz --strip-components=1 -C /tmp/libreoffice \
    && rm /tmp/libreoffice.tar.gz \
    && rm -rf /var/lib/apt/lists/*

FROM mcr.microsoft.com/dotnet/aspnet:${DOTNET_VERSION}-noble

USER root

RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        fontconfig \
        fonts-dejavu-core \
        fonts-liberation \
        libicu74 \
        libxinerama1 \
        libnss3 \
        libdbus-1-3 \
        libcairo2 \
        libglib2.0-0t64 \
        libcups2t64 \
        libgtk-3-0t64 \
        libpango-1.0-0 \
        libpangocairo-1.0-0 \
        libatk1.0-0t64 \
        libatk-bridge2.0-0t64 \
        libgdk-pixbuf-2.0-0 \
        libx11-6 \
        libxext6 \
        libxrender1 \
        libxrandr2 \
        libxv1 \
        libxfixes3 \
        libxcomposite1 \
        libxcursor1 \
        libxdamage1 \
        libxi6 \
        libsm6 \
        libice6 \
        libxkbcommon0 \
    && rm -rf /var/lib/apt/lists/*

RUN --mount=type=bind,from=libreoffice-download,source=/tmp/libreoffice/DEBS,target=/tmp/libreoffice/DEBS,ro \
    apt-get update \
    && find /tmp/libreoffice/DEBS -maxdepth 1 -type f -name '*.deb' \
        ! -name '*dbg*' \
        ! -name '*help*' \
        ! -name '*l10n*' \
        ! -name '*dict-*' \
        ! -name '*debian-menus*' \
        ! -name '*gnome*' \
        ! -name '*kde*' \
        -print0 \
        | xargs -0 apt-get install -y --no-install-recommends \
    && soffice_bin="$(find /usr/lib /opt -type f -name soffice -print -quit)" \
    && test -n "$soffice_bin" \
    && ln -s "$soffice_bin" /usr/local/bin/libreoffice \
    && ln -s "$soffice_bin" /usr/local/bin/soffice \
    && "$soffice_bin" --version | grep -F '7.6.7.2' \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd --system --gid 1101 appgroup \
    && useradd --system \
        --uid 1101 \
        --gid appgroup \
        --create-home \
        --home-dir /home/appuser \
        --shell /bin/sh \
        appuser

WORKDIR /app

ENV ASPNETCORE_HTTP_PORTS=8080
ENV HOME=/home/appuser
ENV DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false

EXPOSE 8080

USER 1101:1101

ENTRYPOINT ["dotnet"]
