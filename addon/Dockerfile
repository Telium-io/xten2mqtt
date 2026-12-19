# XTen2MQTT in Home Assistant's Debian 13 base image.  Installs the published Debian 13 package.
# Copyright: Telium
FROM ghcr.io/home-assistant/base-debian:trixie

# The published package to install, and its checksum.  Change both together, with version in config.yaml.
ARG XTEN2MQTT_VERSION=1.4.3
ARG XTEN2MQTT_SHA256=6585e394f346961bca9e7e3e163d66b9cdd8c50a76fd754917d09c1a006cc29f

RUN set -e; \
    curl -fsSL --retry 3 -o /tmp/xten2mqtt.deb "https://github.com/Telium-io/xten2mqtt/releases/download/v${XTEN2MQTT_VERSION}/xten2mqtt-${XTEN2MQTT_VERSION}-x86_64-d13.deb"; \
    echo "${XTEN2MQTT_SHA256}  /tmp/xten2mqtt.deb" | sha256sum -c -; \
    apt-get update; \
    apt-get install -y --no-install-recommends /tmp/xten2mqtt.deb; \
    rm -rf /tmp/xten2mqtt.deb /var/lib/apt/lists/*; \
    mkdir -p /usr/share/xten2mqtt; \
    mv /etc/xten2mqtt/samples /etc/xten2mqtt/xten2mqtt.conf /usr/share/xten2mqtt/; \
    rm -rf /etc/xten2mqtt; \
    ln -s /config /etc/xten2mqtt

COPY rootfs /

LABEL io.hass.type="app" io.hass.arch="amd64" io.hass.version="1.4.3"
