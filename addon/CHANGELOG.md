# Changelog

## 1.6.0

- LynX-10: questions asked at connect are sent once, and no longer log "Packet not found in transmit list"
- LynX-10: a late reply no longer risks stopping the program
- Home Assistant app: the Configuration tab has every main setting; controllers and devices are in files
- Home Assistant app: telnet interface on port 3015 is on by default, with a switch in the Configuration tab
- Home Assistant app: Open Web UI button starts the telnet program on your computer
- Home Assistant app: step-by-step help for editing your files in a terminal, with pictures
- Installation guide: Home Assistant app chapters with new pictures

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

- First version of the Home Assistant app (amd64 only), with XTen2MQTT 1.4.3.
