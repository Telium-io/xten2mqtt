# shellcheck shell=bash
# Keeps the settings of a user who updates from version 1.4.6 or earlier.  Used by init.sh, which sets
# CONF and CONF_HEADING.  Copyright: Telium

# A true/false key of the settings file as JSON, or null when it is not there
conf_boolean() {   # section key
    case "$(get_key "${CONF}" "$1" "$2" | tr '[:upper:]' '[:lower:]')" in
        true | yes | 1) echo true ;;
        false | no | 0) echo false ;;
        *) echo null ;;
    esac
}

# The Configuration tab used to have only some settings, in other places (mqtt_host, not mqtt.host), and
# the user could change the rest in xten2mqtt.conf.  Home Assistant still has the old options after the
# update, until options are saved, and the file does not have the heading of this version yet: save
# everything in its new place.
move_old_options() {
    local old new
    old="$(bashio::app.options self)" || return 0
    if ! jq -e 'any(keys[]; startswith("mqtt_") or IN("log_level", "telnet", "controllers"))' <<< "${old}" > /dev/null &&
        { [[ ! -s "${CONF}" ]] || [[ "$(head -n 1 "${CONF}")" == "${CONF_HEADING}" ]]; }; then
        return 0
    fi
    if [[ ! -e "${CONF}" ]]; then touch "${CONF}"; fi
    # shellcheck disable=SC2016  # $... are jq variables
    new="$(jq -c --argjson utc "$(conf_boolean common useUtc)" --argjson iso "$(conf_boolean common useIso)" \
        --argjson logutc "$(conf_boolean logging useUtc)" --argjson logiso "$(conf_boolean logging useIso)" \
        --argjson colors "$(conf_boolean telnetServer ansiCodes)" \
        --arg codes "$(get_key "${CONF}" common supportCodes)" \
        --arg sources "$(get_key "${CONF}" logging debugSources)" \
        --arg delay "$(get_key "${CONF}" mqtt reconnectDelaySec)" \
        --arg alive "$(get_key "${CONF}" mqtt keepAliveSec)" '
        def given: with_entries(select(.value != null and .value != "" and .value != []));
        def number: if test("^[0-9]+$") then tonumber else null end;
        . as $old
        | {mqtt: (($old.mqtt // {})
                + ($old | with_entries(select((.key | startswith("mqtt_")) and .value != null) | .key |= ltrimstr("mqtt_")))
                + ({reconnect_delay: ($delay | number), keep_alive: ($alive | number)} | given)),
           telnet_interface: (($old.telnet_interface // {}) + ({enabled: $old.telnet, colors: $colors} | given)),
           logging: (($old.logging // {}) + ({level: $old.log_level, utc: $logutc, iso: $logiso,
                debug_sources: ($sources | ascii_downcase | split("|") | map(gsub("^\\s+|\\s+$"; "")) | map(select(. != "")))} | given)),
           general: (($old.general // {}) + ({utc: $utc, iso: $iso, support_codes: $codes} | given))}' <<< "${old}")"
    if bashio::app.options self "${new}"; then
        bashio::log.info "Moved your settings to their new places in the Configuration tab."
    else
        bashio::log.fatal "Your settings could not be moved to the new Configuration tab: enter them there."
        exit 1
    fi
    # Test versions of the app set the connection of a controller, with this warning above each key
    sed -i "/^; WARNING - HOME ASSISTANT: set by the app's Configuration tab\\./d" /config/*.controller.conf 2>/dev/null || true
    rm -f /data/controllers.json
}
