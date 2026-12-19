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

# Comment out a key in a section, with an optional comment line kept directly above it.  (XTen2MQTT refuses a
# controller file with a key its connection type does not use.)
unset_key() {   # file section key [comment]
    local new="$1.unset"
    SECTION="$2" KEY="$3" NOTE="${4:-}" awk '
        BEGIN { section = tolower("[" ENVIRON["SECTION"] "]"); key = tolower(ENVIRON["KEY"]); note = ENVIRON["NOTE"] }
        {
            text = tolower($0); gsub(/^[[:space:]]+|\r$/, "", text)
            if (text ~ /^\[/) inside = (index(text, section) == 1)
            if (inside && text ~ ("^" key "[[:space:]]*=")) { held = 0; print "; " $0; next }
            if (held) print note
            held = (note != "" && index($0, note) == 1)
            if (!held) print
        }
        END { if (held) print note }' "$1" > "${new}"
    cat "${new}" > "$1"
    rm -f "${new}"
}

# Optional settings of a controller are applied when they change in the Configuration tab, not at every
# start: some can also be changed from the controller's page in Home Assistant, and XTen2MQTT saves that
# in the controller's file.  The values applied last are kept here, as {"name": {"key": "value"}}.
readonly APPLIED=/data/controllers.json

# Read or change the values applied last: applied <jq filter> [jq arguments]
applied() {
    local filter="$1"
    shift
    if [[ ! -s "${APPLIED}" ]]; then echo '{}' > "${APPLIED}"; fi
    jq -r "$@" "${filter}" "${APPLIED}"
}
save_applied() {
    (umask 077; applied "$@" > "${APPLIED}.new")
    mv "${APPLIED}.new" "${APPLIED}"
}

# Apply one optional setting to a controller's file.  Emptied in the tab: back to the sample's value.
apply_optional() {   # file sample name section key value
    local file="$1" sample="$2" name="$3" section="$4" key="$5" value="$6" before default
    if ! grep -qE "^(; )?${key}=" "${sample}"; then
        if [[ -n "${value}" ]]; then
            bashio::log.warning "Controller ${name}: ${key} in the Configuration tab is not used by this model."
        fi
        return 0
    fi
    # shellcheck disable=SC2016  # $n and $k are jq variables
    before="$(applied '.[$n][$k] // ""' --arg n "${name}" --arg k "${key}")"
    if [[ "${value}" == "${before}" ]]; then return 0; fi
    default="$(sed -n "s/^${key}=//p" "${sample}")"
    if [[ -n "${value:-${default}}" ]]; then
        set_key "${file}" "${section}" "${key}" "${value:-${default}}"
    else
        unset_key "${file}" "${section}" "${key}"
    fi
    # shellcheck disable=SC2016
    save_applied '.[$n][$k] = $v' --arg n "${name}" --arg k "${key}" --arg v "${value}"
}

# Value in quotes, or nothing when it is empty
quoted_option() { if [[ -n "$1" ]]; then quoted "$1"; fi; }

# Make or update the file of a controller in the Configuration tab
# (label: the name the user entered, or nothing)
write_controller() {   # index type name label usb_index
    local tab="controllers[$1]" type="$2" name="$3" label="$4" usb_index="$5"
    local key driver identifier enabled number=1 serial host port protocol
    serial="$(option "${tab}.serial_port")"
    host="$(option "${tab}.server_host")"
    port="$(option "${tab}.server_port")"
    protocol="$(option "${tab}.server_type")"
    protocol="${protocol:-rawtcp}"
    local sample="${DEFAULTS}/samples/${type}.controller.conf"
    local file="/config/${name}.controller.conf"
    local new="${file}.new"
    if [[ "${type}" != "cm15a" && -z "${serial}" && -z "${host}" ]]; then
        bashio::log.fatal "Controller ${name}: choose its serial port in the Configuration tab, or enter the address and port of its serial server."
        exit 1
    fi
    if [[ "${type}" != "cm15a" && -n "${host}" && -z "${port}" ]]; then
        bashio::log.fatal "Controller ${name}: enter the port of its serial server in the Configuration tab."
        exit 1
    fi
    if [[ ! -f "${file}" && -f "${file}.removed" ]]; then
        mv "${file}.removed" "${file}"
    fi
    if [[ -f "${file}" ]]; then
        # The name now stands for another model (its "type=<maker>_<model>" line): start again from the sample
        driver="$(grep -E '^type=[a-z0-9]+_' "${sample}")"
        if ! grep -qF "${driver}" "${file}"; then
            mv "${file}" "${file}.old"
            bashio::log.warning "${file##*/} was for another model: it is kept as ${file##*/}.old"
        fi
    fi
    if [[ -f "${file}" ]]; then
        cp -p "${file}" "${new}"
    else
        cp "${sample}" "${new}"
        chmod 644 "${new}"
        # The identifier must differ from those of all other controllers, also of files the user made
        identifier="${label:-x10_${type}_1}"
        while grep -qsE "^identifier[[:space:]]*=[[:space:]]*${identifier}[[:space:]]*\$" /config/*.controller.conf; do
            number=$((number + 1))
            identifier="${label:-x10_${type}}_${number}"
        done
        set_key "${new}" device identifier "${identifier}"
        if [[ -n "${label}" ]]; then
            set_key "${new}" device name "$(quoted "${label}")"
        elif ((number > 1)); then
            set_key "${new}" device name "$(quoted "X10 ${type^^} Controller ${number}")"
        fi
        # shellcheck disable=SC2016
        save_applied 'del(.[$n])' --arg n "${name}"
        bashio::log.info "Created ${file##*/} in the app's configuration folder."
    fi
    if [[ "${type}" == "cm15a" ]]; then
        set_key "${new}" connection type usb "${TAB_WARNING}"
        set_key "${new}" connection usbIndex "${usb_index}" "${TAB_WARNING}"
    elif [[ -n "${host}" ]]; then
        # The CM17A is operated through the serial control lines, which rawtcp cannot carry
        if [[ "${type}" == "cm17a" && "${protocol}" == "rawtcp" ]]; then protocol=rfc2217; fi
        unset_key "${new}" connection device "${TAB_WARNING}"
        set_key "${new}" connection type "${protocol}" "${TAB_WARNING}"
        set_key "${new}" connection host "$(quoted "${host}")" "${TAB_WARNING}"
        set_key "${new}" connection port "${port}" "${TAB_WARNING}"
    else
        for key in host port; do unset_key "${new}" connection "${key}" "${TAB_WARNING}"; done
        set_key "${new}" connection type serial "${TAB_WARNING}"
        set_key "${new}" connection device "${serial}" "${TAB_WARNING}"
    fi
    apply_optional "${new}" "${sample}" "${name}" device name "$(quoted_option "$(option "${tab}.display_name")")"
    apply_optional "${new}" "${sample}" "${name}" device suggestedArea "$(quoted_option "$(option "${tab}.area")")"
    enabled="$(option "${tab}.enabled")"
    case "${enabled}" in yes) enabled=true ;; no) enabled=false ;; esac
    apply_optional "${new}" "${sample}" "${name}" device enabled "${enabled}"
    apply_optional "${new}" "${sample}" "${name}" device reconnectInterval "$(option "${tab}.reconnect_interval")"
    apply_optional "${new}" "${sample}" "${name}" device transmitPower "$(option "${tab}.transmit_power")"
    apply_optional "${new}" "${sample}" "${name}" device receiverSensitivity "$(option "${tab}.receiver_sensitivity")"
    # Only for an Avocent ESP: XTen2MQTT refuses them with other connections
    if [[ -n "${host}" && "${protocol}" == "avocentesp" ]]; then
        apply_optional "${new}" "${sample}" "${name}" connection espPort "$(option "${tab}.esp_port")"
        apply_optional "${new}" "${sample}" "${name}" connection espAdminPort "$(option "${tab}.esp_admin_port")"
        apply_optional "${new}" "${sample}" "${name}" connection espPassword "$(quoted_option "$(option "${tab}.esp_password")")"
        chmod 600 "${new}"      # it can hold the ESP's password
    else
        for key in espPort espAdminPort espPassword; do
            apply_optional "${new}" "${sample}" "${name}" connection "${key}" ""
        done
    fi
    if cmp -s "${new}" "${file}"; then rm -f "${new}"; else mv "${new}" "${file}"; fi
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

# --- Controllers of the Configuration tab ------------------------------------
# Each has its file, <name>.controller.conf, made from the sample the first time.  Each start updates
# its connection settings from the tab and keeps everything else in the file.
# Any number of controllers of any model: those without a name are called cm11a, cm11a_2, cm11a_3, ...
declare -A listed=()        # file names in use
indexes="$(bashio::config 'controllers|keys')"
for index in ${indexes}; do
    name="$(option "controllers[${index}].name")"
    if [[ -n "${name}" && -n "${listed[${name}]:-}" ]]; then
        bashio::log.fatal "Two controllers are called ${name}: give each its own name in the Configuration tab."
        exit 1
    fi
    if [[ -n "${name}" ]]; then listed[${name}]=1; fi
done
usb_index=0                 # CM15A controllers are on USB and are told apart by their order
for index in ${indexes}; do
    type="$(bashio::config "controllers[${index}].type")"
    name="$(option "controllers[${index}].name")"
    label="${name}"
    if [[ -z "${name}" ]]; then
        name="${type}"
        number=1
        while [[ -n "${listed[${name}]:-}" ]]; do number=$((number + 1)); name="${type}_${number}"; done
        listed[${name}]=1
    fi
    write_controller "${index}" "${type}" "${name}" "${label}" "${usb_index}"
    if [[ "${type}" == "cm15a" ]]; then usb_index=$((usb_index + 1)); fi
done

# A controller taken off the list is no longer used.  Its file is kept under another name, with the
# user's changes, and used again if the controller comes back.  Files the user made are left alone.
for file in /config/*.controller.conf; do
    name="$(basename "${file}" .controller.conf)"
    if [[ -f "${file}" && -z "${listed[${name}]:-}" ]] && grep -qF "${TAB_WARNING}" "${file}"; then
        mv "${file}" "${file}.removed"
        bashio::log.info "Controller ${name} is no longer in the Configuration tab: its file is now ${name}.controller.conf.removed"
    fi
done

if compgen -G "/config/*.controller.conf" > /dev/null; then
    bashio::log.info "Controller files in use: $(cd /config && echo *.controller.conf)"
else
    bashio::log.warning "No X10 controller yet: add one in the Configuration tab, then restart the app."
fi
