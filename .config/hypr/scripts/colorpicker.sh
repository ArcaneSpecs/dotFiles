#!/bin/bash

# grim -g "$(slurp -p)" -t ppm - | convert - -format '%[pixel:p{0,0}]' txt:- | awk '{print $4}' | sed -n '2p' | awk -F '[,()]' '{max = $2; printf "ImVec4(%.1f / max, %.1f / max, %.1f / max, 1.0f)\n", $2, $3, $4}' | wl-copy
# hyprpicker | tr -d '\n' | wl-copy
# echo "(99,109,109)" | awk -F '[,()]' '{max = $2; printf "ImVec4(%.1f / max, %.1f / max, %.1f / max, 1.0f)\n", $2, $3, $4}'


IS_WAYLAND=false
if [[ "$XDG_SESSION_TYPE" == "wayland" ]] && command -v wofi &>/dev/null; then
    IS_WAYLAND=true
elif [[ -n "$WAYLAND_DISPLAY" ]] && command -v wofi &>/dev/null; then
    IS_WAYLAND=true
fi

# Switch color picker output type, 1 for imgui, 0 for hex rgb
PICKER=0

if [ $IS_WAYLAND == true ]; then 
	if [ $PICKER -eq 1 ]; then
		# For ImGui, format example: ImVec4(50.0 / 255.f, 54.0 / 255.f, 57.0 / 255.f, 1.0f)
		hyprpicker | tr -d '\n' | awk -F '' '{printf "ImVec4(%.1f / 255.f, %.1f / 255.f, %.1f / 255.f, 1.0f)\n", strtonum("0x"$2$3), strtonum("0x"$4$5), strtonum("0x"$6$7)}' | wl-copy
	else
		# For normal hex, format example: #273E43
		hyprpicker | tr -d '\n' | wl-copy
	fi
else 
	# TODO: Add x11 colorpicker here
    # Check if xcolor is installed, fallback to sxcs if not
    if command -v xcolor &>/dev/null; then
        if [ $PICKER -eq 1 ]; then
            # Get RGB and format for ImGui
            xcolor -f rgb | awk -F '[,()]' '{printf "ImVec4(%.1f / 255.f, %.1f / 255.f, %.1f / 255.f, 1.0f)\n", $2, $3, $4}' | xclip -selection clipboard
        else
            # Get hex and copy to clipboard
            xcolor | tr -d '\n' | xclip -selection clipboard
        fi
    elif command -v sxcs &>/dev/null; then
        if [ $PICKER -eq 1 ]; then
            sxcs -o --rgb | cut -f 2 | awk '{printf "ImVec4(%.1f / 255.f, %.1f / 255.f, %.1f / 255.f, 1.0f)\n", $1, $2, $3}' | xclip -selection clipboard
        else
            sxcs -o --hex | cut -f 2 | xclip -selection clipboard
        fi
    else
        echo "Error: No X11 color picker found (install xcolor or sxcs)" >&2
        exit 1
    fi
fi
