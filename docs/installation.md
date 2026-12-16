# Installation guide

XTen2MQTT is distributed as native Linux packages (`.rpm` and `.deb`). A PDF copy
of this guide is included in every package and attached to each
[GitHub release](https://github.com/Telium-io/xten2mqtt/releases/latest).

## 1. Prerequisites

- A supported Linux distribution (64-bit or ARM; see the release assets).
- An X10 controller (CM11A, CM15A, CM17A or Lynx10 PLC) connected via serial or USB.
- A reachable MQTT broker (e.g. [Mosquitto](https://mosquitto.org/)). For Home
  Assistant, this is typically the Mosquitto broker add-on.

## 2. Download

Download the package for your distribution from the
[Releases page](https://github.com/Telium-io/xten2mqtt/releases/latest).

## 3. Install

**RPM-based** (Red Hat, Rocky, Alma, Fedora, openSUSE, Amazon Linux):

```bash
sudo dnf install ./xten2mqtt-<version>-<arch>-<distro>.rpm
```

**DEB-based** (Debian, Ubuntu, Raspbian):

```bash
sudo apt install ./xten2mqtt_<version>_<arch>_<distro>.deb
```

The package installs the daemon to `/usr/local/xten2mqtt/`, configuration to
`/etc/xten2mqtt/`, and a systemd service named `xten2mqtt`.

### Host security (SELinux)

On distributions that enforce **SELinux** (Red Hat, Rocky, Alma, Fedora, Amazon
Linux), the package's install scripts automatically apply the file contexts and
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
