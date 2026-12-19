# Changelog

All notable changes to XTen2MQTT are documented here.  This file is generated
from the canonical changelog during the release process.

## [1.5.0] - 2026-12-19
- Packages for every supported Linux distribution; the program is unchanged since 1.4.6
- Home Assistant app: add any number of X10 controllers, of any model, with all their settings, in the Configuration tab
- Home Assistant app: telnet interface on port 3015 is on by default, with a switch in the Configuration tab
- Home Assistant app: the MQTT broker has its own section in the Configuration tab
- Home Assistant app: step-by-step help for editing your files in a terminal

## [1.4.6] - 2026-12-19
- Packages for 64-bit ARM (Raspberry Pi 3 and later), Debian 13
- Home Assistant app for Intel, AMD and 64-bit ARM
- Home Assistant app shows where its configuration files are; installation guide covers the app
- Home Assistant app keeps your changes to xten2mqtt.conf, and marks the settings that its Configuration tab replaces
- New telnet console banner, drawn in Braille dots so that it shows on more terminals
- Problems in the settings, controller and device files are written to the log again
- Event numbers in the log changed: each part of the program has its own range
- A PID file left by a crash no longer stops the next start; two copies started together can no longer both run
- Build date is in UTC

## [1.4.2] - 2026-12-17
- Add log rotation
- Manual updates for prerequisite installation
- Update RPM for epel packages

## [1.4.0] - 2026-12-16
- Including first installation guide PDF
- Fix banner font issues across terminals

## [1.3.3] - 2026-12-16
- Creation of Linux distro specific packages as part of release cycle

## [1.0.1] - 2026-12-16
- First controller working
