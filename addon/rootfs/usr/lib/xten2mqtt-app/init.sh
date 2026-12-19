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
# The folder's name as the user sees it in Home Assistant: the app's host name, with _ for -
FOLDER="app_configs/$(hostname | tr '-' '_')"
readonly FOLDER

# Value in quotes, with \ and " escaped, as XTen2MQTT's settings files require
quoted() {
    local value="${1//\\/\\\\}"
    printf '"%s"' "${value//\"/\\\"}"
}

# Set a key in a section of a settings file and keep the rest of the file as it is.  The key keeps its
# place; if it is only there commented out, that line is used, otherwise it is added to the section (and
# the section to the file).  The file is replaced in one step, and only when something changed.
# An optional comment line is kept directly above the key.
set_key() {   # file section key value [comment]
    local new="$1.new"
    cp -p "$1" "${new}"
    SECTION="$2" KEY="$3" VALUE="$4" NOTE="${5:-}" awk '
        BEGIN { section = tolower("[" ENVIRON["SECTION"] "]"); key = tolower(ENVIRON["KEY"])
                line = ENVIRON["KEY"] "=" ENVIRON["VALUE"]; note = ENVIRON["NOTE"]
                if (note != "") line = note "\n" line }
        FNR == 1 { inside = 0 }
        {
            text = tolower($0); gsub(/^[[:space:]]+|\r$/, "", text); heading = (text ~ /^\[/)
            if (heading) inside = (index(text, section) == 1)
        }
        # First pass: find the line to replace
        NR == FNR {
            if (inside && heading && !start) start = FNR
            if (note != "" && index($0, note) == 1) noted[FNR] = 1
            if (inside && text ~ ("^" key "[[:space:]]*=") && !active) active = FNR
            if (inside && text ~ ("^;[[:space:]]*" key "[[:space:]]*=") && !commented) commented = FNR
            next
        }
        # Second pass: write the file
        FNR == 1 { target = active ? active : commented }
        skipping { skipping = /\\\r?$/; next }                  # rest of a replaced value that ran over several lines
        (FNR in noted) && FNR + 1 == target { next }            # the comment is written again with the key
        FNR == target { print line; skipping = (active && /\\\r?$/); next }
        inside && active && text ~ ("^" key "[[:space:]]*=") { skipping = /\\\r?$/; next }          # the key a second time
        { print }
        FNR == start && !target { print line }
        END { if (!start) print "\n[" ENVIRON["SECTION"] "]\n" line }' "$1" "$1" > "${new}"
    if cmp -s "${new}" "$1"; then rm -f "${new}"; else mv "${new}" "$1"; fi
}

# Set a key of xten2mqtt.conf from the Configuration tab (or from the broker Home Assistant provides)
set_from_tab() {   # section key value
    set_key "${CONF}" "$1" "$2" "$3" "${TAB_WARNING}"
}

# Option value, or nothing when the user left it empty
option() { if bashio::config.has_value "$1"; then bashio::config "$1"; fi; }

# Read the options as they are now, not a copy kept from an earlier start of this container
bashio::cache.flush_all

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

if bashio::config.has_value mqtt_host; then
    host="$(option mqtt_host)"
    port="$(option mqtt_port)"
    username="$(option mqtt_username)"
    password="$(option mqtt_password)"
    tls="$(bashio::config mqtt_tls)"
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
set_from_tab mqtt clientId "$(bashio::config mqtt_client_id)"
set_from_tab mqtt baseTopic "$(quoted "$(bashio::config mqtt_base_topic)")"
set_from_tab mqtt haDiscoveryPrefix "$(quoted "$(bashio::config mqtt_discovery_prefix)")"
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

# --- First controller --------------------------------------------------------
type="$(bashio::config controller_type)"
if compgen -G "/config/*.controller.conf" > /dev/null; then
    bashio::log.info "Using the controller files in the app's configuration folder."
elif [[ "${type}" == "none" ]]; then
    bashio::log.warning "No X10 controller yet: choose one in the Configuration tab, then restart the app."
else
    serial="$(option controller_serial_port)"
    address="$(option controller_host)"
    if [[ "${type}" != "cm15a" && -z "${serial}" && -z "${address}" ]]; then
        bashio::log.fatal "Choose the serial port of the ${type} controller in the Configuration tab, or enter the host and port of its serial server."
        exit 1
    fi
    if [[ "${type}" != "cm15a" && -n "${address}" ]] && ! bashio::config.has_value controller_port; then
        bashio::log.fatal "Enter the port of the serial server (controller_port) in the Configuration tab."
        exit 1
    fi
    file="/config/${type}.controller.conf"
    new="/config/.${type}.new"
    cp "${DEFAULTS}/samples/${type}.controller.conf" "${new}"
    chmod 644 "${new}"
    if [[ "${type}" != "cm15a" ]]; then
        if [[ -n "${address}" ]]; then
            network="$(bashio::config controller_network_type)"
            # The CM17A is operated through the serial control lines, which rawtcp cannot carry
            [[ "${type}" == "cm17a" ]] && network=rfc2217
            set_key "${new}" connection type "${network}"
            set_key "${new}" connection host "$(quoted "${address}")"
            set_key "${new}" connection port "$(option controller_port)"
            # XTen2MQTT refuses a controller file with a key its connection type does not use
            sed -i 's/^device=/; device=/' "${new}"
        else
            set_key "${new}" connection type serial
            set_key "${new}" connection device "${serial}"
        fi
    fi
    mv "${new}" "${file}"
    bashio::log.info "Created ${type}.controller.conf in the app's configuration folder."
fi
