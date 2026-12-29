# XTen2MQTT in Home Assistant's Debian 13 base image.  Installs the published Debian 13 package.
# Copyright: Telium
FROM ghcr.io/home-assistant/base-debian:trixie

# The published packages to install (one per processor type) and their checksums.  The release script
# updates these, with version and arch in config.yaml, when it publishes the Debian 13 packages.
ARG XTEN2MQTT_VERSION=1.7.0
ARG XTEN2MQTT_SHA256_AMD64=cfaedeefa60ba6fede9c2da4f47670a18d05866749e177424cee366293d3c888
ARG XTEN2MQTT_SHA256_ARM64=03423e3e00bf9dc8125588428bd0cc18006f7ba5a1594bdb9fedf18994113aaf

# Home Assistant builds this on the user's computer, so the processor type here is the user's
RUN set -e; \
    case "$(dpkg --print-architecture)" in \
        amd64) cpu=x86_64;  sum="${XTEN2MQTT_SHA256_AMD64}";; \
        arm64) cpu=aarch64; sum="${XTEN2MQTT_SHA256_ARM64}";; \
        *) echo "XTen2MQTT has no package for this processor"; exit 1;; \
    esac; \
    curl -fsSL --retry 3 -o /tmp/xten2mqtt.deb "https://github.com/Telium-io/xten2mqtt/releases/download/v${XTEN2MQTT_VERSION}/xten2mqtt-${XTEN2MQTT_VERSION}-${cpu}-d13.deb"; \
    echo "${sum}  /tmp/xten2mqtt.deb" | sha256sum -c -; \
    apt-get update; \
    apt-get install -y --no-install-recommends busybox /tmp/xten2mqtt.deb; \
    rm -rf /tmp/xten2mqtt.deb /var/lib/apt/lists/*; \
    mkdir -p /usr/share/xten2mqtt; \
    mv /etc/xten2mqtt/samples /etc/xten2mqtt/xten2mqtt.conf /usr/share/xten2mqtt/; \
    rm -rf /etc/xten2mqtt; \
    ln -s /config /etc/xten2mqtt

COPY rootfs /

LABEL io.hass.type="app" io.hass.arch="amd64|aarch64" io.hass.version="${XTEN2MQTT_VERSION}"
