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
  <a href="https://www.paypal.com/cgi-bin/webscr?cmd=_xclick&amp;business=accounting%40telium.io&amp;item_name=Buy+us+a+coffee+-+XTen2MQTT&amp;currency_code=USD&amp;no_shipping=1"><img src="https://img.shields.io/badge/Buy%20us%20a%20coffee-PayPal-FFDD00?logo=paypal&amp;logoColor=white" alt="Buy us a coffee (PayPal)"></a>
</p>

<p align="center">
  <strong>Using Home Assistant OS?</strong> Add this repository to your Home Assistant, then install the XTen2MQTT app:<br><br>
  <a href="https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FTelium-io%2Fxten2mqtt"><img src="https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg" alt="Add the XTen2MQTT repository to Home Assistant"></a><br>
  <a href="#install-as-a-home-assistant-app">Installation steps</a> &middot; <a href="#download--install">Other Linux systems</a>
</p>

---

## Overview

**XTen2MQTT** is a gateway that bridges the [X10](https://en.wikipedia.org/wiki/X10_(industry_standard)) powerline/RF automation protocol to [MQTT](https://mqtt.org/). It lets you monitor and control X10 modules &mdash; lamps, appliances, dimmers, sensors and controllers &mdash; from anything that speaks MQTT.

- **Use it standalone** with *any* MQTT-based home-automation system, dashboard or script. XTen2MQTT publishes device state and accepts commands over plain, well-structured MQTT topics, so it fits into any broker-centric setup.
- **Use it with Home Assistant** for a turnkey experience. XTen2MQTT ships full support for Home Assistant's [MQTT Discovery](https://www.home-assistant.io/integrations/mqtt/#mqtt-discovery), so your X10 devices appear automatically as native entities &mdash; lights, switches, sensors &mdash; making X10 a **first-class citizen** in the Home Assistant world, right alongside Zigbee, Z-Wave and Wi-Fi devices.

It runs as a lightweight native Linux daemon (systemd), talks to your X10 controller over serial, USB **or the network (serial&#8209;over&#8209;IP)**, and needs only a reachable MQTT broker.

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
- [Buy us a coffee](#buy-us-a-coffee)
- [License](#license)

## Features

- **Bidirectional X10 &harr; MQTT bridge** &mdash; reflects X10 activity to MQTT and drives X10 from MQTT.
- **Native Home Assistant integration** via MQTT Discovery &mdash; devices appear automatically, no YAML required.
- **Broker-agnostic** &mdash; works with Mosquitto or any MQTT&nbsp;3.1.1/5 broker; usable without Home Assistant at all.
- **Multiple controller families** &mdash; powerline (PLC) *and* RF, including transmit-only and receive-only RF interfaces (see [below](#supported-hardware)).
- **Local or networked controllers** &mdash; connect over USB/serial, or over the network via serial&#8209;over&#8209;IP (raw TCP/`ser2net`, RFC&nbsp;2217, or an Avocent ESP serial hub).
- **Rich device model** &mdash; lamps, appliances, dimmers (including preset-dim), two-way modules, remotes/keypads and sensors.
- **Robust daemon** &mdash; systemd-managed, automatic restart, PID file, structured logging with selectable levels.
- **Built-in telnet console** for live status and diagnostics.
- **Distribution packages** (`.deb` / `.rpm`) for all major Linux distributions &mdash; download and install.
- **Home Assistant app** &mdash; runs inside Home Assistant OS, with no separate Linux computer.

## Supported hardware

**X10 controllers / interfaces**

| Controller | Connection | Capability | Notes |
|------------|------------|------------|-------|
| **CM11A** | Serial | Powerline &mdash; two-way (send &amp; receive) | Classic X10 computer interface |
| **CM15A** | USB | Powerline **and** RF &mdash; two-way | Also the European **CM15Pro** (same USB IDs) |
| **CM17A "Firecracker"** | Serial | RF &mdash; **transmit only** | Sends X10 RF via the serial DTR/RTS lines |
| **Marrick&nbsp;LynX&#8209;10&nbsp;PLC** | Serial | Powerline &mdash; two-way (send &amp; receive) | Reports its transmit power / receiver sensitivity |
| **MR26A** | Serial | RF &mdash; **receive only** | Hears X10 remotes and motion sensors |
| **W800RF32 / W800RF32A** | Serial | RF &mdash; **receive only** | Also decodes X10 **security** RF (door/window &amp; motion sensors) |

> **Serial over IP** &mdash; any *serial* controller can be reached over the network instead of a local port: raw TCP to a serial device server (e.g. [`ser2net`](https://github.com/cminyard/ser2net)), **RFC&nbsp;2217**, or an **Avocent (Equinox) ESP** serial hub. USB controllers (CM15A) must be locally attached. See the [configuration reference](docs/configuration.md#creating-a-controller).

**Device types** (via bundled configuration templates)

Appliance modules (one- and two-way), lamp/dimmer modules, preset-dimmers, generic modules, keypads and mini-controllers (e.g. HR12A, KR19A, KR22A, LM14A, mini-controller) and more. See the sample files in [`docs/`](docs/) and the installed `samples/` directory.

## Download &amp; install

> **Linux packages live on the [Releases page](https://github.com/Telium-io/xten2mqtt/releases/latest).**
> Download the package for your distribution and install it with your package manager.
>
> **On Home Assistant OS**, see [Install as a Home Assistant app](#install-as-a-home-assistant-app) instead.

XTen2MQTT is built with the version of Qt each distribution provides, Qt 5 or Qt 6. Packages
are built for these distributions (64-bit Intel and AMD, `x86_64`, except where the table says ARM):

| File name ends | Distribution | Qt | Extra repository |
|----------------|--------------|----|------------------|
| `-rh8.rpm` | AlmaLinux, Rocky Linux, Red Hat Enterprise Linux 8 | Qt 5 | none |
| `-rh9.rpm`, `-rh10.rpm` | AlmaLinux, Rocky Linux, Red Hat Enterprise Linux 9 and 10 | Qt 6 | **EPEL** |
| `-d11.deb`, `-d12.deb`, `-d13.deb` | Debian 11, 12 and 13 | Qt 5 | none |
| `-ub22.deb`, `-ub24.deb`, `-ub26.deb` | Ubuntu 22.04, 24.04 and 26.04 | Qt 5 | none |
| `-aarch64-d13.deb` | Debian 13 and Raspberry Pi OS 13 on 64-bit ARM (Raspberry Pi 3 and later) | Qt 5 | none |

**AlmaLinux, Rocky Linux and Red Hat Enterprise Linux 9 and 10** (Qt 6) need **EPEL** (Extra
Packages for Enterprise Linux) for Qt 6 MQTT. Enable it once before installing, or the install
stops with "nothing provides libQt6Mqtt.so.6":

```bash
# AlmaLinux / Rocky Linux 9 and 10
sudo dnf install epel-release

# Red Hat Enterprise Linux 9 (for version 10, use 10 in place of 9 in both lines)
sudo subscription-manager repos --enable codeready-builder-for-rhel-9-$(arch)-rpms
sudo dnf install https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm
```

Then install the package; `dnf` brings in the Qt libraries and libusb (version 8 needs no extra
repository):

```bash
sudo dnf install ./xten2mqtt-<version>-<arch>-<distro>.rpm
```

**Debian and Ubuntu** (Qt 5): the libraries are in the standard repositories, and `apt` installs
them with the package (`dpkg -i` alone does not install dependencies):

```bash
sudo apt install ./xten2mqtt-<version>-<arch>-<distro>.deb
```

**Debian 11 only:** Debian no longer supports version 11, and its servers no longer have some of the
libraries. If `apt` stops with "404 Not Found", use Debian's archive instead, then repeat the
install command:

```bash
sudo mv /etc/apt/sources.list /etc/apt/sources.list.bak
A=http://snapshot.debian.org/archive
D=20260824T000000Z
sudo tee /etc/apt/sources.list <<END
deb [check-valid-until=no] $A/debian/$D bullseye main
deb [check-valid-until=no] $A/debian/$D bullseye-updates main
deb [check-valid-until=no] $A/debian-security/$D bullseye-security main
END
sudo apt update
```

The first command keeps a copy of your list of servers. It replaces the whole list, so copy any other
lines you need from that copy. The archive gets no more security updates: use Debian 12 or 13 for a new
system.

A detailed, step-by-step **[installation guide (PDF)](docs/InstallationGuide.pdf)** is in `docs/`, and a copy is included in every package: it is installed in `/usr/local/xten2mqtt/docs/`, and is in the `docs` folder of the `.tar.gz` release. It covers preparing Home Assistant and MQTT, installation, configuration, the telnet console, controllers, devices and entities, and the Home Assistant device pages.

## Configuration

XTen2MQTT is configured through `/etc/xten2mqtt/xten2mqtt.conf` (INI-style), with per-device and per-controller files. Fully-commented sample templates are installed under `/etc/xten2mqtt/samples/`.

Controllers and devices are added as small per-item files &mdash; the easiest way
is to **copy a ready-made template** from `/etc/xten2mqtt/samples/`, rename it and
edit a few values. At minimum you will set:

- your **X10 controller** type and its serial/USB port (or network host for serial&#8209;over&#8209;IP);
- your **MQTT broker** host, port and credentials;
- the **X10 devices** (and their entities) you want to expose.

Don't know a module's type or address? The built-in telnet console can
**`identify`** a device's type or **`find`** its address for you, and even write
the device file. See [`docs/configuration.md`](docs/configuration.md) for a
complete reference, including creating controllers, devices and entities.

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

### Install as a Home Assistant app

On Home Assistant OS, XTen2MQTT can run inside Home Assistant itself, with no separate Linux computer. It works on
64-bit Intel and AMD systems, Raspberry Pi 3 and later (64-bit), Home Assistant Green and Home Assistant Yellow.

[![Add the XTen2MQTT repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FTelium-io%2Fxten2mqtt)

1. Click the button above. Or, in Home Assistant, open **Settings > Apps > Install app**, choose **Repositories** in the
   top right menu, and add `https://github.com/Telium-io/xten2mqtt`.
2. Choose **XTen2MQTT** in the list and install it. The first installation takes a few minutes.
3. Start the app, then add your X10 controller and devices to the app's files, as the app's **Documentation** tab shows.

If XTen2MQTT already runs on another computer, stop it first. See the [app documentation](addon/DOCS.md).

## Documentation

- Installation guide &mdash; `InstallationGuide.pdf`, included in every package (installed in `/usr/local/xten2mqtt/docs/`)
- [Configuration reference](docs/configuration.md)
- [Changelog](CHANGELOG.md)

## Roadmap

- [ ] **Home Assistant app** &mdash; a web page for controller/device configuration.
- [ ] Expanded device-template library.

## Support

XTen2MQTT is developed and supported by **[Telium](https://www.telium.io)**.

- Commercial support &amp; licensing: <https://www.telium.io> &middot; support@telium.io
- Bugs &amp; feature requests: please use the [issue tracker](https://github.com/Telium-io/xten2mqtt/issues).

## Buy us a coffee

If XTen2MQTT is useful to you, you can buy us a coffee &#9749; through PayPal (card or PayPal account):

<p>
  <a href="https://www.paypal.com/cgi-bin/webscr?cmd=_xclick&amp;business=accounting%40telium.io&amp;item_name=Buy+us+a+coffee+-+XTen2MQTT&amp;currency_code=USD&amp;no_shipping=1&amp;amount=5.00"><img src="https://img.shields.io/badge/%E2%98%95%20one%20coffee-%245-FFDD00?logo=paypal" alt="One coffee: $5"></a>
  <a href="https://www.paypal.com/cgi-bin/webscr?cmd=_xclick&amp;business=accounting%40telium.io&amp;item_name=Buy+us+a+coffee+-+XTen2MQTT&amp;currency_code=USD&amp;no_shipping=1&amp;amount=10.00"><img src="https://img.shields.io/badge/%E2%98%95%E2%98%95%20two%20coffees-%2410-FFDD00?logo=paypal" alt="Two coffees: $10"></a>
  <a href="https://www.paypal.com/cgi-bin/webscr?cmd=_xclick&amp;business=accounting%40telium.io&amp;item_name=Buy+us+a+coffee+-+XTen2MQTT&amp;currency_code=USD&amp;no_shipping=1&amp;amount=25.00"><img src="https://img.shields.io/badge/%E2%98%95%E2%98%95%E2%98%95%20a%20round-%2425-FFDD00?logo=paypal" alt="A round: $25"></a>
  <a href="https://www.paypal.com/cgi-bin/webscr?cmd=_xclick&amp;business=accounting%40telium.io&amp;item_name=Buy+us+a+coffee+-+XTen2MQTT&amp;currency_code=USD&amp;no_shipping=1"><img src="https://img.shields.io/badge/your%20choice-any%20amount-FFDD00?logo=paypal" alt="Any amount"></a>
</p>

Amounts are in US dollars. This is a thank-you to the developers, not a charitable donation, and it is not
needed to use XTen2MQTT.

## License

XTen2MQTT is **proprietary, licensed software**. &copy; Telium. All rights reserved.
The software is distributed in binary form under the terms of the end-user licence agreement &mdash; see [`LICENSE`](LICENSE). This repository contains documentation and distribution packages only; it does not include source code.
