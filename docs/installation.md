# Installation guide

XTen2MQTT is distributed as native Linux packages (`.rpm` and `.deb`) on the
[GitHub release](https://github.com/Telium-io/xten2mqtt/releases/latest) page. The full
step-by-step [installation guide (PDF)](InstallationGuide.pdf) is here in `docs/`, and a copy is
included in every package.

> **Home Assistant OS:** XTen2MQTT can run inside Home Assistant as an app (formerly called an add-on), with no
> separate Linux computer. Follow [Install as a Home Assistant app](#install-as-a-home-assistant-app) below
> instead of sections 1 to 6, which are for a Linux computer.

## 1. Prerequisites

- A supported 64-bit Linux distribution, Intel/AMD (x86_64) or ARM (aarch64): see the table in section 3.
- An X10 controller (CM11A, CM15A, CM17A or Lynx10 PLC) connected via serial or USB.
- A reachable MQTT broker (e.g. [Mosquitto](https://mosquitto.org/)). For Home
  Assistant, this is typically the Mosquitto broker app (formerly add-on).

## 2. Download

Download the package for your distribution from the
[Releases page](https://github.com/Telium-io/xten2mqtt/releases/latest).

## 3. Install

XTen2MQTT is built with the version of Qt each distribution provides:

| File name ends | Distribution | Qt | Extra repository |
|----------------|--------------|----|------------------|
| `-rh8.rpm` | AlmaLinux, Rocky Linux, Red Hat Enterprise Linux 8 | Qt 5 | none |
| `-rh9.rpm`, `-rh10.rpm` | AlmaLinux, Rocky Linux, Red Hat Enterprise Linux 9 and 10 | Qt 6 | **EPEL** |
| `-d11.deb`, `-d12.deb`, `-d13.deb` | Debian 11, 12 and 13 | Qt 5 | none |
| `-ub22.deb`, `-ub24.deb`, `-ub26.deb` | Ubuntu 22.04, 24.04 and 26.04 | Qt 5 | none |
| `-aarch64-d13.deb` | Debian 13 and Raspberry Pi OS 13 on 64-bit ARM (Raspberry Pi 3 and later) | Qt 5 | none |

On version 9 and 10 of AlmaLinux, Rocky Linux and Red Hat Enterprise Linux, enable **EPEL** first (`sudo dnf install epel-release` on Alma and Rocky; see the
[README](../README.md#download--install) for Red Hat), or the install stops with
"nothing provides libQt6Mqtt.so.6".

**RPM-based** (AlmaLinux, Rocky Linux, Red Hat Enterprise Linux 8, 9 and 10):

```bash
sudo dnf install ./xten2mqtt-<version>-<arch>-<distro>.rpm
```

**DEB-based** (Debian 11, 12 and 13; Ubuntu 22.04, 24.04 and 26.04):

```bash
sudo apt install ./xten2mqtt-<version>-<arch>-<distro>.deb
```

The package installs the daemon to `/usr/local/xten2mqtt/`, configuration to
`/etc/xten2mqtt/`, and a systemd service named `xten2mqtt`.

### Host security (SELinux)

On distributions that enforce **SELinux** (AlmaLinux, Rocky Linux and Red Hat
Enterprise Linux), the package's install scripts automatically apply the file contexts and
policy adjustments the daemon needs to start under systemd and to access its
serial/USB controller. No manual `semanage`/`restorecon` steps are required for a
standard installation. If you run a heavily customised policy, review the
packaged notes before installing.

## 4. Configure

Edit `/etc/xten2mqtt/xten2mqtt.conf` and the device/controller files. Start from
the fully-commented templates in `/etc/xten2mqtt/samples/`. See the
[configuration reference](configuration.md).

At minimum, set:

1. the **controller** type and its serial/USB device path;
2. the **MQTT broker** host, port and credentials;
3. the **X10 devices** to expose.

## 5. Start the service

```bash
sudo systemctl enable --now xten2mqtt
systemctl status xten2mqtt
journalctl -u xten2mqtt -f
```

## 6. Verify

- Confirm the service is `active (running)`.
- Watch your MQTT broker for XTen2MQTT topics (and, with Home Assistant MQTT
  Discovery enabled, confirm devices appear automatically).
- Operate an X10 device and confirm state is reflected over MQTT.

## Install as a Home Assistant app

The app is experimental. It works on 64-bit Intel and AMD systems, Raspberry Pi 3 and later (64-bit), Home
Assistant Green and Home Assistant Yellow.

1. If XTen2MQTT already runs on another computer with the same MQTT broker, stop it.
2. Install and start the **Mosquitto broker** app and the **MQTT** integration, unless you have your own broker.
3. Open **Settings > Apps > Install app**, choose **Repositories** in the top right menu, and add
   `https://github.com/Telium-io/xten2mqtt`.
4. Choose **XTen2MQTT** in the list and install it. Home Assistant builds the app on your system: it downloads
   the XTen2MQTT package from GitHub and the libraries it needs from Debian, so it needs internet access and a
   few minutes.
5. Choose your X10 controller in the app's **Configuration** tab, then start the app.

The [app documentation](../addon/DOCS.md) describes where your controller and device files are, how to edit them,
and updates, backups and removal.

## Uninstall

This is for the Linux packages. For the Home Assistant app, see its [documentation](../addon/DOCS.md).

**RPM:** `sudo dnf remove xten2mqtt` &nbsp; **DEB:** `sudo apt remove xten2mqtt`

Removal stops and disables the service and reverts the host-security adjustments
made at install time. Your `/etc/xten2mqtt/` configuration is preserved unless you
purge it.
