# Changelog

## 1.4.6

- Packages for 64-bit ARM (Raspberry Pi 3 and later), Debian 13
- Home Assistant app for Intel, AMD and 64-bit ARM
- Home Assistant app shows where its configuration files are; installation guide covers the app
- Home Assistant app keeps your changes to xten2mqtt.conf, and marks the settings that its Configuration tab replaces
- New telnet console banner, drawn in Braille dots so that it shows on more terminals
- Problems in the settings, controller and device files are written to the log again
- Event numbers in the log changed: each part of the program has its own range
- A PID file left by a crash no longer stops the next start; two copies started together can no longer both run
- Build date is in UTC

## 1.4.3

- First version of the Home Assistant app (experimental, amd64 only), with XTen2MQTT 1.4.3.
