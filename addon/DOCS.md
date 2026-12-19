# XTen2MQTT

## Before you start

- **Use only one XTen2MQTT.** If XTen2MQTT already runs on another computer with the same MQTT broker, stop
  it before you start this app. Two copies would both answer for the same devices in Home Assistant.
- Install and start the **Mosquitto broker** app and the **MQTT** integration, or have your own MQTT broker.
- Connect your X10 controller to the Home Assistant computer, or to a serial server on your network.

## Set up

1. Open the **Configuration** tab.
2. Under **X10 controllers**, choose **Add** and select the model of your controller. Then choose its **serial
   port**. For a controller on a serial server, enter the server's **address** and **port** instead. The CM15A
   needs neither: it is found on USB.
3. Repeat this for each controller. You can have any number, also several of the same model: give those a
   **name** each, so that they cannot be mixed up when you remove one.
4. Save, then start the app.
5. Open the **Log** tab. You should see `Connected to` followed by your controller.
6. In Home Assistant, open **Settings > Devices & services > MQTT**. The bridge and the controller are listed.

Each controller in the list has its own file, made by the app. At every start the app updates the connection
settings in it from the Configuration tab and keeps your other changes. If you take a controller off the list,
its file is kept with `.removed` at the end of its name, and is used again if you add the controller back.
Controller files that you make yourself also work, and the app does not change them.

All settings of a controller are in the list. Only the model and the connection are required: a setting you leave
empty keeps its usual value. You can also change the transmit power, the receiver sensitivity and whether the
controller is enabled on the controller's page in Home Assistant. The change you made last is used.

**If you used version 1.4.6:** the update keeps your settings, and your controller files keep working although the
list is empty. You can add such a controller to the list: its **name** is its file's name without
`.controller.conf`.

## Add your X10 devices

Each X10 device has a small file in the app's configuration folder (see "Your files" below).

1. Open the `samples` folder and copy the sample for your device, for example `lamp.device.conf`.
2. Put the copy in the folder above `samples`. Its name must end in `.device.conf`.
3. Edit it: set `identifier` and `name` under `[device]`, and the X10 `address` under `[entity1]`.
   Use a different `identifier` for every device.
4. Restart the app. The device appears in Home Assistant.

The [configuration reference](https://github.com/Telium-io/xten2mqtt/blob/main/docs/configuration.md)
describes every setting. Where it says `/etc/xten2mqtt`, use the app's configuration folder.

## Your files

Your files are in a Home Assistant folder of their own. **They are not in `/config`**, which holds Home
Assistant's own settings. The folder is next to it, inside `app_configs`, and its name ends in `_xten2mqtt`.
The app's **Log** tab shows the full name at every start. Some Home Assistant apps show `app_configs` under
its earlier name, `addon_configs`: it is the same folder.

| File | What it is |
| ---- | ---------- |
| `*.controller.conf` | Your X10 controllers. The app makes a file for each controller in the Configuration tab. |
| `*.device.conf` | Your X10 devices. |
| `samples/` | Samples to copy. Written again at every start, so do not edit them here. |
| `xten2mqtt.conf` | Main settings. You can edit it, except the settings marked `WARNING - HOME ASSISTANT`: those are set at every start from the Configuration tab. It contains your MQTT password. |
| `devices.state` | The last known state of your devices. Written by XTen2MQTT; do not edit it. |

### Open the folder

- **Samba share** app: connect from your computer to `\\<your Home Assistant address>\app_configs`.
- **File editor** app: it shows only Home Assistant's own configuration folder at first. In its
  **Configuration** tab, turn off `enforce_basepath`, save and restart it. Then go up to the top folder and
  open `app_configs`.
- **Terminal & SSH** app: a terminal window in your browser, with the nano text editor. See the steps below.

Restart XTen2MQTT after every change: it reads its files only when it starts.

### Edit your files in a terminal

This example adds a lamp. Use the same steps to edit any other file.

1. **Open a terminal window.** Open **Settings > Apps > Install app**, then choose and install **Terminal & SSH**.
   Start it and choose **Open Web UI**: the terminal window opens in your browser. (If you already use another
   SSH or terminal app, use that.)
2. **Go to the XTen2MQTT folder** and list your files. Type the `*` characters as shown:

   ```
   cd /a*_configs/*_xten2mqtt
   ls
   ```
3. **Copy a sample** to a new file. The name is yours to choose, but it must end in `.device.conf`. To change an
   existing file, skip this step:

   ```
   ls samples
   cp samples/lamp.device.conf kitchen_lamp.device.conf
   ```
4. **Edit the file** with the nano text editor:

   ```
   nano kitchen_lamp.device.conf
   ```

   Move with the arrow keys and type your changes; the comments in the file explain each setting. To save, press
   Ctrl+O, then Enter. To leave the editor, press Ctrl+X.
5. **Restart XTen2MQTT:** open **Settings > Apps > XTen2MQTT** and choose **Restart**. Then check the **Log** tab: it shows any mistake found in your files.

If a command answers `Permission denied`, put `sudo` in front of it, for example `sudo nano xten2mqtt.conf`.

### Updates, backups and removal

- **Updates** keep your files. Only `samples` is written again. In `xten2mqtt.conf`, only the settings from the
  Configuration tab are updated.
- **Backups:** your files are in every Home Assistant backup that includes this app. Restoring the app
  replaces the whole folder with the copy in the backup.
- **Uninstalling** keeps your files, unless you choose to delete the app's data too.

### Other settings

The Configuration tab has the settings most people need. The others, such as local time instead of UTC, or the
console colours, are in `xten2mqtt.conf`: edit them there and restart the app. Leave `address` and `port` in
`[telnetServer]` as they are, or the console cannot be reached.

## Telnet interface (management console)

The telnet interface shows the state of the bridge, controllers and devices, and can send X10 commands. Connect
with `telnet <your Home Assistant address> 3015`.

It is on when you install the app. **It has no password**, so anyone on your network can use it. To turn it off,
switch off **Telnet interface** in the Configuration tab and restart the app.

## MQTT broker

Leave the MQTT broker settings empty to use the broker that Home Assistant provides. To use another broker,
enter its host, port, user name and password.

## If something is wrong

- **No MQTT broker found:** install and start the Mosquitto broker app, or enter your own broker.
- **Cannot open the port:** check that the controller is plugged in and no other integration uses the port.
- **No controllers defined, with a warning in the settings:** a value in the controller file is not valid, or
  the file has a setting that its connection type does not use. Compare it with the sample.

## Support

[Report a problem](https://github.com/Telium-io/xten2mqtt/issues) or write to support@telium.io.
