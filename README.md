<p align="center">
  <img src="docs/images/logo.png" alt="XTen2MQTT" height="96">
</p>

<h1 align="center">XTen2MQTT</h1>

<p align="center">
  <strong>A complete X10&nbsp;&harr;&nbsp;MQTT gateway for home automation.</strong><br>
  Bring decades-old X10 hardware into the modern MQTT world &mdash; standalone, or as a first-class citizen in Home Assistant.
</p>

<p align="center">
  <a href="https://github.com/Telium-io/xten2mqtt/releases/latest"><img src="https://img.shields.io/github/v/release/Telium-io/xten2mqtt?label=latest%20release" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/platform-Linux-informational" alt="Platform: Linux">
  <img src="https://img.shields.io/badge/packages-deb%20%7C%20rpm-blue" alt="Packages: deb | rpm">
  <img src="https://img.shields.io/badge/license-Proprietary-red" alt="License: Proprietary">
  <a href="https://www.home-assistant.io/"><img src="https://img.shields.io/badge/Home%20Assistant-MQTT%20Discovery-41BDF5" alt="Home Assistant MQTT Discovery"></a>
</p>

---

## Overview

**XTen2MQTT** is a gateway that bridges the [X10](https://en.wikipedia.org/wiki/X10_(industry_standard)) powerline/RF automation protocol to [MQTT](https://mqtt.org/). It lets you monitor and control X10 modules &mdash; lamps, appliances, dimmers, sensors and controllers &mdash; from anything that speaks MQTT.

- **Use it standalone** with *any* MQTT-based home-automation system, dashboard or script. XTen2MQTT publishes device state and accepts commands over plain, well-structured MQTT topics, so it fits into any broker-centric setup.
- **Use it with Home Assistant** for a turnkey experience. XTen2MQTT ships full support for Home Assistant's [MQTT Discovery](https://www.home-assistant.io/integrations/mqtt/#mqtt-discovery), so your X10 devices appear automatically as native entities &mdash; lights, switches, sensors &mdash; making X10 a **first-class citizen** in the Home Assistant world, right alongside Zigbee, Z-Wave and Wi-Fi devices.

It runs as a lightweight native Linux daemon (systemd), talks directly to your X10 controller over serial/USB, and needs only a reachable MQTT broker.

## Table of contents

- [Features](#features)
- [Supported hardware](#supported-hardware)
- [Download &amp; install](#download--install)
- [Configuration](#configuration)
- [Running the service](#running-the-service)
- [Home Assistant](#home-assistant)
- [Documentation](#documentation)
- [Roadmap](#roadmap)
- [Support](#support)
- [License](#license)

## Features

- **Bidirectional X10 &harr; MQTT bridge** &mdash; reflects X10 activity to MQTT and drives X10 from MQTT.
- **Native Home Assistant integration** via MQTT Discovery &mdash; devices appear automatically, no YAML required.
- **Broker-agnostic** &mdash; works with Mosquitto or any MQTT&nbsp;3.1.1/5 broker; usable without Home Assistant at all.
- **Multiple controller families** supported (see [below](#supported-hardware)).
- **Rich device model** &mdash; lamps, appliances, dimmers (including preset-dim), two-way modules, keypads and sensors.
- **Robust daemon** &mdash; systemd-managed, automatic restart, PID file, structured logging with selectable levels.
- **Built-in telnet console** for live status and diagnostics.
- **Distribution packages** (`.deb` / `.rpm`) for all major Linux distributions &mdash; download and install.

## Supported hardware

**X10 controllers / interfaces**

| Controller | Interface | Notes |
|------------|-----------|-------|
| CM11A      | Serial    | Two-way powerline computer interface |
| CM15A      | USB       | Powerline + RF transceiver |
| CM17A      | Serial    | "Firecracker" RF transmitter |
| Lynx10&nbsp;PLC | Serial | Two-way powerline interface |

**Device types** (via bundled configuration templates)

Appliance modules (one- and two-way), lamp/dimmer modules, preset-dimmers, generic modules, keypads and mini-controllers (e.g. HR12A, KR19A, KR22A, LM14A, mini-controller) and more. See the sample files in [`docs/`](docs/) and the installed `samples/` directory.

## Download &amp; install

> **Linux packages live on the [Releases page](https://github.com/Telium-io/xten2mqtt/releases/latest).**
> Download the package for your distribution and install it with your package manager.

**RPM-based** (Red Hat, Rocky, Alma, Fedora, openSUSE, Amazon Linux):

```bash
sudo rpm -i xten2mqtt-<version>-<arch>-<distro>.rpm
# or: sudo dnf install ./xten2mqtt-<version>-<arch>-<distro>.rpm
```

**DEB-based** (Debian, Ubuntu, Raspbian):

```bash
sudo dpkg -i xten2mqtt_<version>_<arch>_<distro>.deb
# or: sudo apt install ./xten2mqtt_<version>_<arch>_<distro>.deb
```

A detailed, step-by-step **installation guide (PDF)** is included in every package and is also published with each [release](https://github.com/Telium-io/xten2mqtt/releases/latest). See [`docs/installation.md`](docs/installation.md) for the online version.

## Configuration

XTen2MQTT is configured through `/etc/xten2mqtt/xten2mqtt.conf` (INI-style), with per-device and per-controller files. Fully-commented sample templates are installed under `/etc/xten2mqtt/samples/`.

At minimum you will set:

- your **X10 controller** type and serial/USB port;
- your **MQTT broker** host, port and credentials;
- the **X10 devices** you want to expose.

See [`docs/configuration.md`](docs/configuration.md) for a complete reference.

## Running the service

XTen2MQTT installs a systemd unit:

```bash
sudo systemctl enable --now xten2mqtt
systemctl status xten2mqtt
journalctl -u xten2mqtt -f
```

The daemon runs from `/usr/local/xten2mqtt/` and writes its PID to `/run/xten2mqtt.pid`. It restarts automatically on failure and honours a "Restart Bridge" request issued from Home Assistant.

## Home Assistant

With an MQTT broker configured in Home Assistant, XTen2MQTT's devices are **discovered automatically** &mdash; no manual entity configuration. Lamps and dimmers appear as lights, appliance modules as switches, and two-way modules report state back to Home Assistant. A "Restart Bridge" button is exposed so you can restart the gateway from the HA UI.

> A native Home Assistant **add-on (Docker)** that installs XTen2MQTT directly from the Home Assistant UI is on the [roadmap](#roadmap).

## Documentation

- [Installation guide](docs/installation.md)
- [Configuration reference](docs/configuration.md)
- [Changelog](CHANGELOG.md)

## Roadmap

- [ ] **Home Assistant add-on** &mdash; a Docker image installable directly from the Home Assistant Add-on Store, with an Ingress web UI for controller/device configuration.
- [ ] Expanded device-template library.

## Support

XTen2MQTT is developed and supported by **[Telium](https://www.telium.io)**.

- Commercial support &amp; licensing: <https://www.telium.io> &middot; support@telium.io
- Bugs &amp; feature requests: please use the [issue tracker](https://github.com/Telium-io/xten2mqtt/issues).

## License

XTen2MQTT is **proprietary, licensed software**. &copy; Telium. All rights reserved.
The software is distributed in binary form under the terms of the end-user licence agreement &mdash; see [`LICENSE`](LICENSE). This repository contains documentation and distribution packages only; it does not include source code.
