# Configuration reference

XTen2MQTT reads its configuration from `/etc/xten2mqtt/xten2mqtt.conf`, an
INI-style file organised into stanzas. Fully-commented templates for every
controller and device type are installed under `/etc/xten2mqtt/samples/`.

## File format

- Keys are **not** case sensitive.
- Continue a long value on a new line with a trailing backslash (`\`).
- Values containing spaces must be quoted; values without spaces should not be.
- For keys that accept multiple values, separate them with a pipe (`|`).
- Spaces around the `=` separator are ignored.

## Stanzas

### `[common]`
Global settings, e.g. `useUtc`, `useIso`, and Telium `supportCodes` (normally
left commented out unless requested by support).

### `[logging]`
Controls log destinations and verbosity. Levels, from least to most verbose:
`none`, `error`, `warning`, `information`, `debug`, `all`. For troubleshooting,
set `fileLevel=debug`.

### Controller configuration
Select your X10 controller and its serial/USB port. Templates are provided for:

- `cm11a.controller.conf` (CM11A, serial)
- `cm15a.controller.conf` (CM15A, USB)
- `cm17a.controller.conf` (CM17A, serial RF)
- `lynx10plc.controller.conf` (Lynx10 PLC, serial)

### Device configuration
Define each X10 device (house/unit code, type, capabilities). Templates include
appliance modules (one- and two-way), lamps, dimmers, preset-dimmers, generic
modules, keypads and mini-controllers (e.g. HR12A, KR19A, KR22A, LM14A). See
`device_capabilities.txt` in the samples directory for the full capability list.

### MQTT / Home Assistant
Set your broker host, port and credentials. With Home Assistant MQTT Discovery
enabled, XTen2MQTT publishes discovery messages so devices appear as native
entities automatically; a "Restart Bridge" control is exposed to Home Assistant.

## Applying changes

After editing configuration, restart the service:

```bash
sudo systemctl restart xten2mqtt
```
