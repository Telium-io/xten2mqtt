#!/command/with-contenv bashio
# Prepares XTen2MQTT's settings each time the Home Assistant app starts.  Copyright: Telium
#   /config/xten2mqtt.conf  main settings: made from the default file when missing.  Each start updates
#                           the settings of the Configuration tab in it and keeps everything else.
#                           A real file, not a link: XTen2MQTT reads the other files from its folder.
#   /config                 the user's controller and device files (*.controller.conf, *.device.conf)
set -e

readonly DEFAULTS=/usr/share/xten2mqtt
readonly CONF=/config/xten2mqtt.conf
# Put above every key that the Configuration tab sets in that file
readonly TAB_WARNING="; WARNING - HOME ASSISTANT: set by the app's Configuration tab.  A change made here is replaced at the next start."
# The folder's name as the user sees it in Home Assistant: the app's full name there
FOLDER="app_configs/$(bashio::app.slug)"
readonly FOLDER
# shellcheck source-path=SCRIPTDIR
source "$(dirname "${BASH_SOURCE[0]}")/settings_file.sh"
source "$(dirname "${BASH_SOURCE[0]}")/controllers.sh"

# Set a key of xten2mqtt.conf from the Configuration tab (or from the broker Home Assistant provides)
set_from_tab() {   # section key value
    set_key "${CONF}" "$1" "$2" "$3" "${TAB_WARNING}"
}

# Option value, or nothing when the user left it empty
option() { if bashio::config.has_value "$1"; then bashio::config "$1"; fi; }

# Up to version 1.4.6 the broker's options were not in a section of their own (mqtt_host, not mqtt.host).
# Home Assistant still has them after the update, until the options are saved: save them in their new place.
move_old_options() {
    local old new
    old="$(bashio::app.options self)" || return 0
    if ! jq -e 'any(keys[]; startswith("mqtt_"))' <<< "${old}" > /dev/null; then return 0; fi
    new="$(jq -c '{log_level, telnet: (.telnet // true), controllers: (.controllers // []),
        mqtt: ((.mqtt // {}) + (with_entries(select((.key | startswith("mqtt_")) and .value != null)
                                             | .key |= ltrimstr("mqtt_"))))}' <<< "${old}")"
    if bashio::app.options self "${new}"; then
        bashio::log.info "Moved the broker settings of the Configuration tab to their new section."
    else
        bashio::log.fatal "The broker settings could not be moved to their new section: enter them in the Configuration tab."
        exit 1
    fi
}

# Read the options as they are now, not a copy kept from an earlier start of this container
bashio::cache.flush_all
move_old_options

# --- Main settings -----------------------------------------------------------
umask 077
if [[ ! -s "${CONF}" ]]; then
    {
        echo "; Home Assistant app: settings marked WARNING - HOME ASSISTANT are set at every start from the app's"
        echo "; Configuration tab, so change them there.  Your changes to all other settings in this file are kept."
        cat "${DEFAULTS}/xten2mqtt.conf"
    } > "${CONF}"
    bashio::log.info "Created xten2mqtt.conf in the app's configuration folder."
fi
# The first versions of the app wrote the whole file at every start, and said so at the top
sed -i -e '1,2{/^; Home Assistant app: this file is written again at every start/d' \
       -e "/^; app's Configuration tab, not here\\.\$/d}" "${CONF}"
chmod 600 "${CONF}"          # it holds the MQTT password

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

set_from_tab mqtt host "$(quoted "${host}")"
set_from_tab mqtt port "${port:-1883}"
set_from_tab mqtt username "$(quoted "${username}")"
set_from_tab mqtt password "$(quoted "${password}")"
set_from_tab mqtt useTls "${tls}"
set_from_tab mqtt clientId "$(bashio::config mqtt.client_id)"
set_from_tab mqtt baseTopic "$(quoted "$(bashio::config mqtt.base_topic)")"
set_from_tab mqtt haDiscoveryPrefix "$(quoted "$(bashio::config mqtt.discovery_prefix)")"
# The telnet interface is turned off by letting it listen only on this computer, not on the network
if bashio::config.true telnet; then
    set_from_tab telnetServer address Any
else
    set_from_tab telnetServer address LocalHostIPv4
fi
set_from_tab telnetServer port 3015
set_from_tab logging fileLevel "$(bashio::config log_level)"

# --- The user's folder -------------------------------------------------------
umask 022
mkdir -p /config/samples
cp -f "${DEFAULTS}"/samples/* /config/samples/
bashio::log.info "Your controller and device files are in the Home Assistant folder ${FOLDER} (next to /config, not in it)"
bashio::log.info "To edit them, use the Samba share or File editor app: see this app's Documentation tab."
if ! compgen -G "/config/*.device.conf" > /dev/null; then
    bashio::log.info "No X10 devices yet: copy a file from ${FOLDER}/samples to ${FOLDER}, edit it, then restart the app."
fi

# --- Controllers -------------------------------------------------------------
set_up_controllers
