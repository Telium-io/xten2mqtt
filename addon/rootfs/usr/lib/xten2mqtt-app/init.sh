#!/command/with-contenv bashio
# Prepares XTen2MQTT's settings each time the Home Assistant app starts.  Copyright: Telium
#   /config/xten2mqtt.conf  main settings: written at every start from the app's Configuration tab, which has
#                           all of them.  It is here because XTen2MQTT reads the other files from its folder.
#   /config                 the user's controller and device files (*.controller.conf, *.device.conf)
set -e

readonly DEFAULTS=/usr/share/xten2mqtt
readonly CONF=/config/xten2mqtt.conf
# The folder's name as the user sees it in Home Assistant: the app's full name there
FOLDER="app_configs/$(bashio::app.slug)"
readonly FOLDER
# shellcheck source-path=SCRIPTDIR
source "$(dirname "${BASH_SOURCE[0]}")/settings_file.sh"

# Option value, or nothing when the user left it empty
option() { if bashio::config.has_value "$1"; then bashio::config "$1"; fi; }

# Read the options as they are now, not a copy kept from an earlier start of this container
bashio::cache.flush_all

# --- Main settings -----------------------------------------------------------
umask 077                    # the file holds the MQTT password
if bashio::config.has_value mqtt.host; then
    host="$(option mqtt.host)"
    port="$(option mqtt.port)"
    username="$(option mqtt.username)"
    password="$(option mqtt.password)"
    tls="$(bashio::config mqtt.tls)"
    bashio::log.info "MQTT broker from the Configuration tab: ${host}"
elif bashio::services.available "mqtt"; then
    host="$(bashio::services mqtt host)"
    port="$(bashio::services mqtt port)"
    username="$(bashio::services mqtt username)"
    password="$(bashio::services mqtt password)"
    tls="$(bashio::services mqtt ssl)"
    bashio::log.info "MQTT broker provided by Home Assistant: ${host}"
else
    bashio::log.fatal "No MQTT broker found."
    bashio::log.fatal "Install and start the Mosquitto broker app, or enter your broker in the Configuration tab."
    exit 1
fi
[[ "${tls}" == "true" ]] || tls=false
# The telnet interface is turned off by letting it listen only on this computer, not on the network
if bashio::config.true telnet_interface.enabled; then telnet_address=Any; else telnet_address=LocalHostIPv4; fi
debug_sources="$(option logging.debug_sources | paste -sd '|')"

new="${CONF}.tab"
{
    echo "; ***** WARNING - HOME ASSISTANT *****"
    echo "; This file is written again at every start of the app.  Do not edit it: change these settings in the"
    echo "; app's Configuration tab.  Controllers and devices are in the other files of this folder."
    cat "${DEFAULTS}/xten2mqtt.conf"
} > "${new}"
set_key "${new}" common useUtc "$(bashio::config general.utc)"
set_key "${new}" common useIso "$(bashio::config general.iso)"
if bashio::config.has_value general.support_codes; then
    set_key "${new}" common supportCodes "$(bashio::config general.support_codes)"
fi
set_key "${new}" logging fileLevel "$(bashio::config logging.level)"
set_key "${new}" logging useUtc "$(bashio::config logging.utc)"
set_key "${new}" logging useIso "$(bashio::config logging.iso)"
set_key "${new}" logging debugSources "${debug_sources:-all}"
set_key "${new}" telnetServer address "${telnet_address}"
set_key "${new}" telnetServer port 3015
set_key "${new}" telnetServer ansiCodes "$(bashio::config telnet_interface.colors)"
set_key "${new}" mqtt host "$(quoted "${host}")"
set_key "${new}" mqtt port "${port:-1883}"
set_key "${new}" mqtt username "$(quoted "${username}")"
set_key "${new}" mqtt password "$(quoted "${password}")"
set_key "${new}" mqtt clientId "$(bashio::config mqtt.client_id)"
set_key "${new}" mqtt baseTopic "$(quoted "$(bashio::config mqtt.base_topic)")"
set_key "${new}" mqtt haDiscoveryPrefix "$(quoted "$(bashio::config mqtt.discovery_prefix)")"
set_key "${new}" mqtt reconnectDelaySec "$(bashio::config mqtt.reconnect_delay)"
set_key "${new}" mqtt keepAliveSec "$(bashio::config mqtt.keep_alive)"
set_key "${new}" mqtt useTls "${tls}"
mv "${new}" "${CONF}"

# --- The user's folder -------------------------------------------------------
# Name the serial ports, which the user needs for a controller file.  A port has a permanent name in
# by-id when it is on USB.  (A built-in port without hardware has type 0.)
list_serial_ports() {
    local port target ports=() known=" "
    for port in /dev/serial/by-id/*; do
        if [[ ! -e "${port}" ]]; then continue; fi
        target="$(readlink -f "${port}")"
        ports+=("${port}")
        known+="${target} "
    done
    for port in /dev/ttyUSB* /dev/ttyACM* /dev/ttyAMA* /dev/ttyS*; do
        if [[ ! -c "${port}" || "${known}" == *" ${port} "* ]]; then continue; fi
        if [[ "${port}" == /dev/ttyS* && "$(cat "/sys/class/tty/${port##*/}/type" 2>/dev/null || echo 0)" == 0 ]]; then continue; fi
        ports+=("${port}")
    done
    if [[ ${#ports[@]} -eq 0 ]]; then
        bashio::log.info "Serial ports on this computer: none"
    else
        bashio::log.info "Serial ports on this computer:"
        for port in "${ports[@]}"; do bashio::log.info "    ${port}"; done
    fi
}

umask 022
# The Telnet Interface page (served by the telnet-page service) says so when the telnet interface is off
mkdir -p /run/telnet-page
if bashio::config.true telnet_interface.enabled; then telnet_state=on; else telnet_state=off; fi
sed "s/data-state=\"@STATE@\"/data-state=\"${telnet_state}\"/" /usr/share/xten2mqtt-app/telnet.html > /run/telnet-page/index.html

mkdir -p /config/samples
cp -f "${DEFAULTS}"/samples/* /config/samples/
bashio::log.info "Your controller and device files are in the Home Assistant folder ${FOLDER} (next to /config, not in it)"
bashio::log.info "The Documentation tab of this app explains how to edit them."
list_serial_ports
if compgen -G "/config/*.controller.conf" > /dev/null; then
    bashio::log.info "Controller files in use: $(cd /config && echo *.controller.conf)"
else
    bashio::log.warning "No X10 controller yet: copy its file from ${FOLDER}/samples to ${FOLDER}, edit it, then restart the app."
fi
if ! compgen -G "/config/*.device.conf" > /dev/null; then
    bashio::log.info "No X10 devices yet: copy a file from ${FOLDER}/samples to ${FOLDER}, edit it, then restart the app."
fi
