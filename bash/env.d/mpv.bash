! _cmd 'mpv' && return

if [[ -f "${CONFD:="$HOME/.config"}/mpv/mpv.conf" ]]; then
    export MPV_D="${CONFD}/mpv"
    export MPVRC="${MPV_D}/mpv.conf"
fi
