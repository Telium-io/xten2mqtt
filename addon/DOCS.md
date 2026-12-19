# XTen2MQTT

## Before you start

- **Use only one XTen2MQTT.** If XTen2MQTT already runs on another computer with the same MQTT broker, stop
  it before you start this app. Two copies would both answer for the same devices in Home Assistant.
- Install and start the **Mosquitto broker** app and the **MQTT** integration, or have your own MQTT broker.
- Connect your X10 controller to the Home Assistant computer, or to a serial server on your network.

## Set up

1. Open the **Configuration** tab.
2. Choose your **X10 controller**.
3. Choose its **serial port**. For a controller on a serial server, enter the server's **host** and **port**
   instead. The CM15A needs neither: it is found on USB.
4. Save, then start the app.
5. Open the **Log** tab. You should see `Connected to` followed by your controller.
6. In Home Assistant, open **Settings > Devices & services > MQTT**. The bridge and the controller are listed.

The app uses these choices to make the first controller file, and does not change the file afterwards. To
change the controller later, edit that file (see below), or delete it and restart the app.

## Add your X10 devices

Each X10 device has a small file in the app's configuration folder. The folder is inside `app_configs`
(`addon_configs` on older versions) and its name ends in `_xten2mqtt`. You can open it with the Samba share
or a file editor app that has access to all app configuration folders.

1. Open the `samples` folder and copy the sample for your device, for example `lamp.device.conf`.
2. Put the copy in the folder above `samples`. Its name must end in `.device.conf`.
3. Edit it: set `identifier` and `name` under `[device]`, and the X10 `address` under `[entity1]`.
   Use a different `identifier` for every device.
4. Restart the app. The device appears in Home Assistant.

The [configuration reference](https://github.com/Telium-io/xten2mqtt/blob/main/docs/configuration.md)
describes every setting. Where it says `/etc/xten2mqtt`, use the app's configuration folder.

Do not edit `xten2mqtt.conf`: the app writes it again at every start from the Configuration tab. It contains
your MQTT password.

## Management console

XTen2MQTT has a telnet console that can show status and identify or find X10 devices. **It has no password**,
so its port is closed by default. To open it, enter `3015` in the **Network** section of the Configuration
tab and restart the app. Then run `telnet <your Home Assistant address> 3015`. Open it only on a network you
trust.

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
