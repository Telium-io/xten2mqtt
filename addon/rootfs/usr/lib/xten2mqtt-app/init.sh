#!/command/with-contenv bashio
# Prepares XTen2MQTT's settings each time the Home Assistant app starts.  Copyright: Telium
#   /config/xten2mqtt.conf  main settings, written again at every start from the Configuration tab.
#                           A real file, not a link: XTen2MQTT reads the other files from its folder.
#   /config                 the user's controller and device files (*.controller.conf, *.device.conf)
set -e

readonly DEFAULTS=/usr/share/xten2mqtt
readonly CONF=/config/xten2mqtt.conf

# Value in quotes, with \ and " escaped, as XTen2MQTT's settings files require
quoted() {
    local value="${1//\\/\\\\}"
    printf '"%s"' "${value//\"/\\\"}"
}

# Set a key in a section of a settings file; an existing key (also a commented-out one) keeps its place
set_key() {   # file section key value
    SECTION="$2" KEY="$3" VALUE="$4" awk '
        BEGIN { section = tolower("[" ENVIRON["SECTION"] "]"); key = tolower(ENVIRON["KEY"])
                line = ENVIRON["KEY"] "=" ENVIRON["VALUE"] }
        /^[[:space:]]*\[/ {
            if (inside && !done) { print line; done = 1 }
            name = tolower($0); sub(/^[[:space:]]*/, "", name); inside = (index(name, section) == 1)
        }
        inside && !done {
            text = tolower($0); sub(/^;?[[:space:]]*/, "", text)
            if (text ~ ("^" key "[[:space:]]*=")) { print line; done = 1; next }
        }
        { print }
        END { if (inside && !done) print line }' "$1" > "$1.new"
    cat "$1.new" > "$1"
    rm -f "$1.new"
}

# Option value, or nothing when the user left it empty
option() { if bashio::config.has_value "$1"; then bashio::config "$1"; fi; }

# Read the options as they are now, not a copy kept from an earlier start of this container
bashio::cache.flush_all

# --- Main settings -----------------------------------------------------------
umask 077
{
    echo "; Home Assistant app: this file is written again at every start.  Change these settings in the"
    echo "; app's Configuration tab, not here."
    cat "${DEFAULTS}/xten2mqtt.conf"
} > "${CONF}"
chmod 600 "${CONF}"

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

set_key "${CONF}" mqtt host "$(quoted "${host}")"
set_key "${CONF}" mqtt port "${port:-1883}"
set_key "${CONF}" mqtt username "$(quoted "${username}")"
set_key "${CONF}" mqtt password "$(quoted "${password}")"
set_key "${CONF}" mqtt useTls "${tls}"
set_key "${CONF}" mqtt clientId "$(bashio::config mqtt_client_id)"
set_key "${CONF}" mqtt baseTopic "$(quoted "$(bashio::config mqtt_base_topic)")"
set_key "${CONF}" mqtt haDiscoveryPrefix "$(quoted "$(bashio::config mqtt_discovery_prefix)")"
set_key "${CONF}" logging fileLevel "$(bashio::config log_level)"

# --- The user's folder -------------------------------------------------------
umask 022
mkdir -p /config/samples
cp -f "${DEFAULTS}"/samples/* /config/samples/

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
