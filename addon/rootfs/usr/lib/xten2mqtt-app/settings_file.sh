# shellcheck shell=bash
# Functions that read and change XTen2MQTT's settings files.  Used by init.sh.  Copyright: Telium

# Value in quotes, with \ and " escaped, as XTen2MQTT's settings files require
quoted() {
    local value="${1//\\/\\\\}"
    printf '"%s"' "${value//\"/\\\"}"
}

# Value of a key in a section of a settings file, without quotes; nothing when it is not there
get_key() {   # file section key
    SECTION="$2" KEY="$3" awk '
        BEGIN { section = tolower("[" ENVIRON["SECTION"] "]"); key = tolower(ENVIRON["KEY"]) }
        {
            sub(/\r$/, ""); text = $0; sub(/^[[:space:]]+/, "", text)
            if (text ~ /^\[/) inside = (index(tolower(text), section) == 1)
            if (!inside || tolower(text) !~ ("^" key "[[:space:]]*=")) next
            sub(/^[^=]*=[[:space:]]*/, "", text)
            if (text ~ /^"/) {              # in quotes: up to the closing quote, with \" and \\ as one character
                value = ""
                for (i = 2; i <= length(text); i++) {
                    c = substr(text, i, 1)
                    if (c == "\"") break
                    if (c == "\\") c = substr(text, ++i, 1)
                    value = value c
                }
            } else { value = text; sub(/[[:space:]]+(;.*)?$/, "", value) }
            print value
            exit
        }' "$1"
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
