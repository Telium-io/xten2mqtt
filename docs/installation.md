# Installation guide

XTen2MQTT is distributed as native Linux packages (`.rpm` and `.deb`) on the
[GitHub release](https://github.com/Telium-io/xten2mqtt/releases/latest) page. The full
step-by-step [installation guide (PDF)](InstallationGuide.pdf) is here in `docs/`, and a copy is
included in every package.

## 1. Prerequisites

- A supported 64-bit (x86_64) Linux distribution: see the table in section 3.
- An X10 controller (CM11A, CM15A, CM17A or Lynx10 PLC) connected via serial or USB.
- A reachable MQTT broker (e.g. [Mosquitto](https://mosquitto.org/)). For Home
  Assistant, this is typically the Mosquitto broker add-on.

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

The Qt 5 builds have Qt MQTT built in. On version 9 and 10 of AlmaLinux, Rocky Linux and Red Hat
Enterprise Linux, enable **EPEL** first (`sudo dnf install epel-release` on Alma and Rocky; see the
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

## Uninstall

**RPM:** `sudo dnf remove xten2mqtt` &nbsp; **DEB:** `sudo apt remove xten2mqtt`

Removal stops and disables the service and reverts the host-security adjustments
made at install time. Your `/etc/xten2mqtt/` configuration is preserved unless you
purge it.
