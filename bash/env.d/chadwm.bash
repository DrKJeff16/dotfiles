if [[ $- != *i* ]] || [[ $UID == 0   ]] || ! [[ -d "$HOME/.config/chadwm" ]] || ! [[ -x "$HOME/.config/chadwm/scripts/run.sh" ]]; then
    return
fi

export CHADWM_CFG="$HOME/.config/chadwm"

! [[ -d "$HOME/.config/eww" ]] && command cp -r "$CHADWM_CFG/eww" "$HOME/.config/eww"
! [[ -f "$HOME/.Xresources" ]] && command cp -r "$CHADWM_CFG/.Xresources" "$HOME"
