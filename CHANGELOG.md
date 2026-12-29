# Changelog

All notable changes to XTen2MQTT are documented here.  This file is generated
from the canonical changelog during the release process.

## [1.7.1] - 2026-12-28
- The update check asks Telium's new service, which knows XTen2MQTT's versions: the log no longer says "latest version 0.0.0"

## [1.7.0] - 2026-12-28
- ** ATTENTION ** The telnet interface is now on port 3061 (was 3015), also in the Home Assistant app: each Telium product has its own range of ports (XTen2MQTT: 3060-3069). A .conf file that sets the port keeps it; change firewall rules and bookmarks that use 3015
- ** ATTENTION ** Exit codes follow the layout shared by all Telium products: telnet interface start failure 21 (was 128), bridge 88 (was 129), MQTT client 89 (was 131); a command line error is 1, --help and --version end with 0
- ** ATTENTION ** devices.state (what XTen2MQTT remembers about each device across restarts) is now a standard settings file (format=2). An older file is reported in the log and replaced, so the device states start empty once
- The MQTT user name and password can be kept in the keychain (value @NAME), managed with the keychain commands of the telnet interface
- Names of settings and sections ignore upper and lower case in xten2mqtt.conf and the controller and device files
- Event numbers in the log changed: each Telium product and library has its own range
- Installation guide: what to do with your files after an upgrade, and the new exit codes

## [1.6.0] - 2026-12-19
- LynX-10: questions asked at connect are sent once, and no longer log "Packet not found in transmit list"
- LynX-10: a late reply no longer risks stopping the program
- Home Assistant app: the Configuration tab has every main setting; controllers and devices are in files
- Home Assistant app: telnet interface on port 3015 is on by default, with a switch in the Configuration tab
- Home Assistant app: Open Web UI button starts the telnet program on your computer
- Home Assistant app: step-by-step help for editing your files in a terminal, with pictures
- Installation guide: Home Assistant app chapters with new pictures

## [1.5.0] - 2026-12-19
- Packages for every supported Linux distribution; the program is unchanged since 1.4.6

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
