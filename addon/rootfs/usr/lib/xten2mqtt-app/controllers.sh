# shellcheck shell=bash
# Keeps the controllers in the app's Configuration tab and the controller files the same.  Used by init.sh,
# which sets DEFAULTS and TAB_WARNING.  Copyright: Telium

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
        driver="$(get_key "${sample}" device type)"
        if [[ "$(get_key "${file}" device type)" != "${driver}" ]]; then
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

# The names (so the file names) of the controllers in the Configuration tab.  Those without a name are
# called cm11a, cm11a_2, cm11a_3, ...
declare -A listed=()        # names in use
declare -a names=()         # name of each controller, in the order of the list
name_controllers() {
    local index indexes name number type
    listed=() names=()
    indexes="$(bashio::config 'controllers|keys')"
    for index in ${indexes}; do
        name="$(option "controllers[${index}].name")"
        if [[ -z "${name}" ]]; then continue; fi
        if [[ -n "${listed[${name}]:-}" ]]; then
            bashio::log.fatal "Two controllers are called ${name}: give each its own name in the Configuration tab."
            exit 1
        fi
        listed[${name}]=1
        names[index]="${name}"
    done
    for index in ${indexes}; do
        if [[ -n "${names[index]:-}" ]]; then continue; fi
        type="$(bashio::config "controllers[${index}].type")"
        name="${type}"
        number=1
        while [[ -n "${listed[${name}]:-}" ]]; do number=$((number + 1)); name="${type}_${number}"; done
        listed[${name}]=1
        names[index]="${name}"
    done
}

# Model in the Configuration tab of a controller file, or nothing when it is not a known one
model_of_file() {   # file
    local driver sample
    driver="$(get_key "$1" device type)"
    for sample in "${DEFAULTS}"/samples/*.controller.conf; do
        if [[ -n "${driver}" && "$(get_key "${sample}" device type)" == "${driver}" ]]; then
            basename "${sample}" .controller.conf
        fi
    done
}

# The controller of a file as an entry of the Configuration tab (JSON), or a reason (return code 1)
# why it cannot be one
entry_of_file() {   # file name cm15a_count
    local file="$1" name="$2" cm15a_count="$3" type connection device="" link enabled
    type="$(model_of_file "${file}")"
    connection="$(get_key "${file}" connection type)"
    if [[ ! "${name}" =~ ^[A-Za-z0-9_-]{1,40}$ ]]; then echo "its file name has other characters than letters, digits, _ and -"; return 1; fi
    if [[ -z "${type}" ]]; then echo "its model is not known"; return 1; fi
    if [[ "${connection}" == "usb" ]]; then
        local usb_index
        usb_index="$(get_key "${file}" connection usbIndex)"
        # The order in the list is the number of the CM15A
        if [[ "${usb_index:-0}" != "${cm15a_count}" ]]; then echo "it is not the next CM15A in order"; return 1; fi
    elif [[ "${connection}" == "serial" ]]; then
        device="$(get_key "${file}" connection device)"
        # Home Assistant does not start an app with a serial port that is not there
        if [[ ! -c "${device}" ]]; then echo "its serial port ${device} is not there now"; return 1; fi
        # Home Assistant lists a port under its permanent name, when it has one
        for link in /dev/serial/by-id/*; do
            if [[ "$(readlink -f "${link}")" == "$(readlink -f "${device}")" ]]; then device="${link}"; break; fi
        done
    fi
    case "$(get_key "${file}" device enabled | tr '[:upper:]' '[:lower:]')" in
        true | yes | 1) enabled=yes ;;
        false | no | 0) enabled=no ;;
        *) enabled="" ;;
    esac
    # shellcheck disable=SC2016  # $... are jq variables
    jq -nc --arg type "${type}" --arg name "${name}" --arg device "${device}" --arg connection "${connection}" \
        --arg host "$(get_key "${file}" connection host)" --arg port "$(get_key "${file}" connection port)" \
        --arg display "$(get_key "${file}" device name)" --arg area "$(get_key "${file}" device suggestedArea)" \
        --arg enabled "${enabled}" --arg reconnect "$(get_key "${file}" device reconnectInterval)" \
        --arg power "$(get_key "${file}" device transmitPower)" \
        --arg sensitivity "$(get_key "${file}" device receiverSensitivity)" \
        --arg espport "$(get_key "${file}" connection espPort)" \
        --arg espadmin "$(get_key "${file}" connection espAdminPort)" \
        --arg esppassword "$(get_key "${file}" connection espPassword)" '
        def number: if . == "" then "" else tonumber end;
        ({type: $type, name: $name, display_name: $display, area: $area, enabled: $enabled,
          reconnect_interval: ($reconnect | number), transmit_power: ($power | number),
          receiver_sensitivity: ($sensitivity | number)}
         + (if $connection == "serial" then {serial_port: $device}
            elif $connection == "usb" then {}
            else {server_host: $host, server_port: ($port | number), server_type: $connection} end)
         + (if $connection == "avocentesp" then {esp_port: ($espport | number),
                esp_admin_port: ($espadmin | number), esp_password: $esppassword} else {} end))
        | with_entries(select(.value != ""))' 2>/dev/null || { echo "its settings could not be read"; return 1; }
}

# Show the controllers whose files the user made, or copied from another computer, in the Configuration tab
list_user_controllers() {
    local file name entry options new cm15a_count added=""
    options="$(bashio::app.options self)" || return 0
    new="${options}"
    for file in /config/*.controller.conf; do
        name="$(basename "${file}" .controller.conf)"
        if [[ ! -f "${file}" || -n "${listed[${name}]:-}" ]] || grep -qF "${TAB_WARNING}" "${file}"; then continue; fi
        cm15a_count="$(jq '[.controllers[]? | select(.type == "cm15a")] | length' <<< "${new}")"
        if entry="$(entry_of_file "${file}" "${name}" "${cm15a_count}")"; then
            new="$(jq -c --argjson entry "${entry}" '.controllers += [$entry]' <<< "${new}")"
            added="${added} ${name}"
        else
            bashio::log.warning "Controller ${name} is used, but cannot be shown in the Configuration tab: ${entry}."
        fi
    done
    if [[ -z "${added}" ]]; then return 0; fi
    if bashio::app.options self "${new}"; then
        bashio::log.info "Added to the list in the Configuration tab:${added}"
        name_controllers
    else
        bashio::log.warning "These controllers are used, but could not be added to the Configuration tab:${added}"
    fi
}

# Make, update or put aside the controller files, so that they match the Configuration tab.
# Each controller has its file, <name>.controller.conf, made from the sample the first time.  Each start
# updates its connection settings from the tab and keeps everything else in the file.
set_up_controllers() {
    local index type file name
    local usb_index=0       # CM15A controllers are on USB and are told apart by their order
    name_controllers
    list_user_controllers
    for index in "${!names[@]}"; do
        type="$(bashio::config "controllers[${index}].type")"
        write_controller "${index}" "${type}" "${names[index]}" "$(option "controllers[${index}].name")" "${usb_index}"
        if [[ "${type}" == "cm15a" ]]; then usb_index=$((usb_index + 1)); fi
    done

    # A controller taken off the list is no longer used.  Its file is kept under another name, with the
    # user's changes, and used again if the controller comes back.  Files the user made have no
    # warning of the tab in them and are left alone.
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
}
