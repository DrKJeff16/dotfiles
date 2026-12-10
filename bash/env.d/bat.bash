if ! _cmd 'bat' && ! _cmd 'batcat'; then
    return
fi

export BATRC="${CONFD:="$HOME/.config"}/bat/config"
