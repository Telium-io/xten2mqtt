# XTen2MQTT

## Before you start

- **Use only one XTen2MQTT.** If XTen2MQTT already runs on another computer with the same MQTT broker, stop
  it before you start this app. Two copies would both answer for the same devices in Home Assistant.
- Install and start the **Mosquitto broker** app and the **MQTT** integration, or have your own MQTT broker.
- Connect your X10 controller to the Home Assistant computer, or to a serial server on your network.

## Set up

1. Open the **Configuration** tab. Its settings are in four sections: click one to open it. If you use your own MQTT broker, open **MQTT broker** and enter its host, port,
   user name and password. Leave the host empty to use the broker Home Assistant provides.
2. Save, then start the app.
3. Add your X10 controller, as described next.

![The four sections of the Configuration tab](https://raw.githubusercontent.com/Telium-io/xten2mqtt/main/docs/images/app_configuration.png)

## Add your X10 controller

Each X10 controller has a small file in the app's configuration folder (see "Your files" below).

1. Open the `samples` folder and copy the sample for your controller, for example `cm11a.controller.conf`.
2. Put the copy in the folder above `samples`. Its name must end in `.controller.conf`.
3. Edit it. Under `[connection]`:
   - on a serial or USB port: keep `type=serial` and set `device` to the name of the port, for example
     `/dev/ttyUSB0`. Home Assistant lists the ports under **Settings > System > Hardware > All hardware**;
   - on a serial server: set `type=rawtcp`, set `host` and `port`, and remove the `;` in front of them. Put a `;`
     in front of `device`;
   - the CM15A is found on USB and needs no changes.
4. Restart the app. The **Log** tab should show `Connected to` followed by your controller.
5. In Home Assistant, open **Settings > Devices & services > MQTT**. The bridge and the controller are listed.

You can have any number of controllers, also several of the same model. Make a file for each, with a different
`identifier` under `[device]`.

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
Assistant's own settings. The folder is next to it: `/app_configs/4184f9ab_xten2mqtt`. Some Home Assistant
apps show `app_configs` under its earlier name, `addon_configs`: it is the same folder.

| File | What it is |
| ---- | ---------- |
| `*.controller.conf` | Your X10 controllers. |
| `*.device.conf` | Your X10 devices. |
| `samples/` | Samples to copy. Written again at every start, so do not edit them here. |
| `xten2mqtt.conf` | Main settings, written at every start from the Configuration tab. Do not edit it. It contains your MQTT password. |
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
2. **Go to the XTen2MQTT folder** and list your files:

   ```
   cd /app_configs/4184f9ab_xten2mqtt
   ls
   ```

   If the terminal answers `No such file or directory`, it uses the folder's earlier name:

   ```
   cd /addon_configs/4184f9ab_xten2mqtt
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

If a command answers `Permission denied`, put `sudo` in front of it, for example `sudo nano kitchen_lamp.device.conf`.

### Updates, backups and removal

- **Updates** keep your files. Only `samples` and `xten2mqtt.conf` are written again.
- **Backups:** your files are in every Home Assistant backup that includes this app. Restoring the app
  replaces the whole folder with the copy in the backup.
- **Uninstalling** keeps your files, unless you choose to delete the app's data too.

## Telnet interface (management console)

The telnet interface helps you set up and troubleshoot your X10 system. With it you can:

- find the address a device is set to (`controller find`);
- identify what type of device is at an address, and create its file (`controller identify`);
- find conflicts: addresses used by more than one device, or by a device you do not know (`controller addresses`);
- watch the X10 messages a controller hears, send X10 commands, and see the state of the bridge, controllers and
  devices.

To connect, use either of these:

- On the app's **Info** tab, choose **Open Web UI**. Your browser starts the telnet program
  of your computer. The computer must have a program that opens `telnet://` links; Windows has none until you
  set one up.
- In a terminal window on your computer, type `telnet <your Home Assistant address> 3015`.

![Open Web UI on the app's Info tab](https://raw.githubusercontent.com/Telium-io/xten2mqtt/main/docs/images/app_info.png)

The page that opens shows the address and port, in case no telnet program starts. **Open Telnet UI** tries again, and
**Back** returns to the app:

![The Telnet Interface page](https://raw.githubusercontent.com/Telium-io/xten2mqtt/main/docs/images/app_telnet.png)


Type `help` for the list of commands.

It is on when you install the app. **It has no password**, so anyone on your network can use it. To turn it off,
switch off **Enable telnet** under **Telnet interface** in the Configuration tab, and restart the app.

## If something is wrong

- **No MQTT broker found:** install and start the Mosquitto broker app, or enter your own broker.
- **Cannot open the port:** check that the controller is plugged in and no other integration uses the port.
- **No controllers defined, with a warning in the settings:** a value in the controller file is not valid, or
  the file has a setting that its connection type does not use. Compare it with the sample.

## Support

[Report a problem](https://github.com/Telium-io/xten2mqtt/issues) or write to support@telium.io.
