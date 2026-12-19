# shellcheck shell=bash
# Functions that change XTen2MQTT's settings files.  Used by init.sh.  Copyright: Telium

# Value in quotes, with \ and " escaped, as XTen2MQTT's settings files require
quoted() {
    local value="${1//\\/\\\\}"
    printf '"%s"' "${value//\"/\\\"}"
}

# Set a key in a section of a settings file and keep the rest of the file as it is.  The key keeps its
# place; if it is only there commented out, that line is used, otherwise it is added to the section.
set_key() {   # file section key value
    local new="$1.new"
    cp -p "$1" "${new}"
    SECTION="$2" KEY="$3" VALUE="$4" awk '
        BEGIN { section = tolower("[" ENVIRON["SECTION"] "]"); key = tolower(ENVIRON["KEY"])
                line = ENVIRON["KEY"] "=" ENVIRON["VALUE"] }
        FNR == 1 { inside = 0; target = active ? active : commented }
        {
            text = tolower($0); gsub(/^[[:space:]]+|\r$/, "", text); heading = (text ~ /^\[/)
            if (heading) inside = (index(text, section) == 1)
        }
        # First pass: find the line to replace
        NR == FNR {
            if (inside && heading && !start) start = FNR
            if (inside && text ~ ("^" key "[[:space:]]*=") && !active) active = FNR
            if (inside && text ~ ("^;[[:space:]]*" key "[[:space:]]*=") && !commented) commented = FNR
            next
        }
        # Second pass: write the file
        FNR == target { print line; next }
        { print }
        FNR == start && !target { print line }' "$1" "$1" > "${new}"
    mv "${new}" "$1"
}
