# Configuration reference

XTen2MQTT is configured with plain INI-style text files in `/etc/xten2mqtt/`:

| File | Purpose |
|------|---------|
| `xten2mqtt.conf` | Global settings: logging, the MQTT broker, Home Assistant and the telnet console. |
| `*.controller.conf` | **One file per X10 controller** (interface). Defines how XTen2MQTT talks to the hardware. |
| `*.device.conf` | **One file per device.** Each device contains one or more *entities* (the things Home Assistant shows). |

Fully-commented **templates for every controller and device type** are installed
under `/etc/xten2mqtt/samples/`. The easiest way to add hardware is to **copy a
template** into `/etc/xten2mqtt/`, rename it, and edit a few values &mdash; see
[The quick way](#the-quick-way-copy-a-sample) below.

> **Home Assistant app:** where this page says `/etc/xten2mqtt`, use the app's folder in Home Assistant
> (`/app_configs/4184f9ab_xten2mqtt`, which is next to `/config`, not in it). In `xten2mqtt.conf`, the
> settings marked `WARNING - HOME ASSISTANT` are set from the app's **Configuration** tab: change them there. Where it says to restart the service, restart the app. See the
> [app documentation](../addon/DOCS.md).

## File format

- Section headers are written in square brackets, e.g. `[device]`.
- Keys are **not** case sensitive.
- Values containing spaces must be quoted (`name="Living Room Lamp"`); values without spaces need no quotes.
- For keys that accept multiple values, separate them with a pipe (`|`).
- Spaces around the `=` separator are ignored.
- Continue a long value on a new line with a trailing backslash (`\`).
- A line beginning with `;` is a comment.

## Global settings &mdash; `xten2mqtt.conf`

### `[common]`
Global options such as `useUtc`, `useIso`, and Telium `supportCodes` (normally
left commented out unless requested by support).

### `[logging]`
Log destinations and verbosity. Levels, least to most verbose: `none`, `error`,
`warning`, `information`, `debug`, `all`. For troubleshooting, set `fileLevel=debug`.

### `[telnetServer]`
The built-in management console (see [identify & find](#discovering-hardware-identify--find)).
Key settings are `address` (interface to listen on), `port` (default **3015**;
`0` picks a random port) and `ansiCodes` (colour output on/off).

### `[mqtt]` / Home Assistant
Set the broker `host`, `port` and credentials. With Home Assistant MQTT Discovery
enabled, XTen2MQTT publishes discovery messages so every entity appears as a
native Home Assistant entity automatically, and a **Restart Bridge** control is
exposed to Home Assistant.

---

## Creating a controller

A **controller** is your X10 interface (CM11A, CM15A, LynX‑10, an RF receiver,
etc.). Create one by copying the matching template from `samples/`:

```bash
cd /etc/xten2mqtt
cp samples/cm11a.controller.conf livingroom.controller.conf
# edit the new file, then restart the service
```

A controller file has two sections.

### `[connection]` &mdash; how XTen2MQTT reaches the hardware

`type=` selects the transport:

| `type` | Connection | Keys used |
|--------|------------|-----------|
| `serial` | Local serial port | `device=/dev/ttyUSB0` |
| `usb` | Local USB (CM15A only) | *(none &mdash; found automatically)* |
| `rawtcp` | **Serial over IP** &mdash; raw TCP to a serial device server (e.g. `ser2net` in raw mode) | `host=`, `port=` |
| `rfc2217` | **Serial over IP** &mdash; Telnet with RFC 2217 serial-port control | `host=`, `port=` |
| `avocentesp` | **Serial over IP** &mdash; Avocent (Equinox) ESP serial hub | `host=`, `port=`, `espPort=`, `espAdminPort=`, `espPassword=` |

> **Serial over IP** lets a controller live anywhere on your network rather than
> plugged into the XTen2MQTT host. Note: over the network XTen2MQTT cannot send a
> serial *break* or change the baud rate, so set the device server to the
> controller's native baud rate. Controllers that rely on the DTR/RTS lines
> (CM17A, MR26A) need `serial`, `rfc2217` or `avocentesp` (not `rawtcp`). The USB
> CM15A must be locally attached.

### `[device]` &mdash; which controller it is

| Key | Meaning |
|-----|---------|
| `type` | The driver (see table below). |
| `identifier` | A unique id for this controller (used in MQTT topics and telnet). |
| `name` | Friendly name. |
| `enabled` | `true`/`false`. |
| `reconnectInterval` | Seconds between reconnection attempts. |

**Supported controllers** (the `type=` value):

| `type` | Controller | Capability |
|--------|------------|------------|
| `x10usa_cm11a` | CM11A (serial) | Powerline, two-way |
| `x10usa_cm15a` | CM15A / CM15Pro (USB) | Powerline **and** RF, two-way |
| `x10usa_cm17a` | CM17A "Firecracker" (serial) | RF, **transmit only** |
| `marrick_lynx_10_plc` | Marrick LynX‑10 PLC (serial) | Powerline, two-way |
| `x10usa_mr26a` | MR26A (serial) | RF, **receive only** |
| `wgl_w800rf32` | WGL W800RF32 / W800RF32A (serial) | RF, **receive only** (incl. X10 *security* RF) |

The LynX‑10 also accepts `transmitPower` and `receiverSensitivity` (0–100).

---

## Creating devices and entities

A **device** is one entry in Home Assistant (e.g. "Living Room Lamp" or "PalmPad
Remote"). Each device contains one or more **entities** &mdash; the individual
controllable or reportable items, each at its own X10 address. A simple lamp is a
device with one entity; an 8‑button remote is one device with eight entities.

Create a device by copying the closest template:

```bash
cd /etc/xten2mqtt
cp samples/lamp.device.conf livingroom_lamp.device.conf
# edit the new file, then restart the service
```

### `[device]` &mdash; the Home Assistant device

| Key | Meaning |
|-----|---------|
| `identifier` | Unique id for the device. |
| `name` | Friendly name shown in Home Assistant. |
| `manufacturer`, `model` | Shown on the HA device page. |
| `battery` | Battery level 0–100 for battery devices, or `0` for mains. |

### `[entity1]`, `[entity2]`, … &mdash; one per address

| Key | Meaning |
|-----|---------|
| `type` | The entity type (`lamp`, `appliance`, `dimmer_preset`, `remote_rf`, …). |
| `key` | A short id unique within the device (becomes part of the MQTT topic). |
| `name` | Entity name (optional; defaults sensibly). |
| `icon` | Optional Home Assistant icon, e.g. `mdi:remote`. |
| `address` | The X10 address: house code + unit, e.g. `A1`, `B7`. |

A single-entity lamp:

```ini
[device]
identifier=x10_lamp_a1
name="Living Room Lamp"
manufacturer="X10"
model="LM465"

[entity1]
type=lamp
key=light
address=A1
```

A multi-entity remote (one device, many entities):

```ini
[device]
identifier=x10_hr12a_a
name="PalmPad Remote"
model="HR12A"

[entity1]
type=remote_rf
key=button1
name="Button 1"
address=A1

[entity2]
type=remote_rf
key=button2
name="Button 2"
address=A2
```

Common entity `type` values include `lamp`, `appliance`, `appliance_2way`,
`dimmer_preset`, `dimmer_preset_2way`, `generic`, `remote_rf`, `security_remote`,
`security_sensor`, `motion_sensor`, `powerflash`, and module-specific types such
as `lm14a`, `tm751`, `um506`. The full capability list is in
`/etc/xten2mqtt/samples/device_capabilities.txt`.

---

## The quick way: copy a sample

You rarely need to write a file from scratch. For almost every real module there
is a ready-made template in `/etc/xten2mqtt/samples/`:

1. Pick the closest template (`ls /etc/xten2mqtt/samples/`).
2. Copy it into `/etc/xten2mqtt/` with a descriptive name ending in
   `.controller.conf` or `.device.conf`.
3. Edit the handful of values that differ (address, name, port/device).
4. Restart the service.

```bash
cp /etc/xten2mqtt/samples/appliance.device.conf /etc/xten2mqtt/porch_light.device.conf
```

---

## Discovering hardware: identify & find

The built-in **telnet console** (`telnet <host> 3015`) includes two interactive
helpers that walk you through setting up a device while you watch it. Both need a
two-way powerline controller (CM11A, CM15A or LynX‑10).

### `controller identify` &mdash; work out *what* a device is

> *Work out the type of the X10 device at an address by testing it while you
> watch, then create its device file.*

When you know a module's **address** but not its exact type, `identify` switches
it on and off (and dims, where applicable), asks you what you observed, decides
the correct entity type, and offers to **write the `.device.conf` file for you**.

```
controller identify <controller> <address>      e.g.  controller identify livingroom A3
```

### `controller find` &mdash; work out *where* a device is

> *Find the address of a device by switching each address on and off in turn
> while you watch it.*

When you have a module but don't know its **address**, `find` steps through the
addresses one at a time, switching each on then off, and you tell it which one
operated the device.

```
controller find <controller>
```

> ⚠️ `find` switches *every* device at each tested address on and then off,
> including other lights and appliances &mdash; anything that was on is left off.
> Tip: turn the target device off first so it is easy to see when it switches on.

(With a single controller configured, the `<controller>` argument is optional.)

---

## Applying changes

After adding or editing any file, restart the service (or the Home Assistant app):

```bash
sudo systemctl restart xten2mqtt
```
