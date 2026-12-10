#!/usr/bin/env bash

DEFAULT_OP="import"
OP=""
OPTIONS=":hvf"

FORCE=0
VERBOSE=0

_cmd() {
    if [[ $# -eq 0 ]]; then
        error "What command?"
        return 127
  fi

    while [[ $# -gt 0 ]]; do
        command -v "$1" &> /dev/null || return 1
        shift
  done
    return 0
}

_die() {
    local EC=0

    if [[ $# -gt 0 ]]; then
        EC="$1"
        shift
  fi
    exit "$EC"
}

_usage() {
    local EC=0

    if [[ $# -gt 0 ]]; then
        EC="$1"
        shift
  fi

    _die "$EC"
}

_import_files() {
    local origins=(
        "$HOME/.bash_aliases"
        "$HOME/.bash_completion"
        "$HOME/.bash_functions"
        "$HOME/.bash_logout"
        "$HOME/.bash_profile"
        "$HOME/.bashrc"
  )
    for F in "${origins[@]}"; do
        if [[ -r $F   ]]; then
            if [[ $FORCE -eq 1 ]]; then
            cp -v "$F" ./bash/"$(basename "$F" | cut -d '.' -f2-)" || true
      else
            cp -vi "$F" ./bash/"$(basename "$F" | cut -d '.' -f2-)" || true
      fi
    fi
  done

    rm -rf ./bash/env.d
    cp -rv "$HOME/.env.d" ./bash/env.d || return 1
    return 0
}

_export_files() {
    local origins=(
        "bash_aliases"
        "bash_completion"
        "bash_functions"
        "bash_logout"
        "bash_profile"
        "bashrc"
  )
    for F in ./bash/bash*; do
        if [[ -r $F   ]]; then
            if [[ $FORCE -eq 1 ]]; then
            cp -v "$F" "$HOME/.$(basename "$F")" || true
      else
            cp -vi "$F" "$HOME/.$(basename "$F")" || true
      fi
    fi
  done

    rm -rf "$HOME/.env.d"
    cp -rv ./bash/env.d "$HOME/.env.d"
    return 0
}

! _cmd 'cp' 'basename' 'cut' && _die 127

if [[ $# -eq 0 ]]; then
    OP="${DEFAULT_OP}"
else
    while getopts "$OPTIONS" OPTION; do
        case "$OPTION" in
            h) _usage 0 ;;
            v) VERBOSE=1 ;;
            f) FORCE=1 ;;
            *) _usage 1 ;;
    esac
  done
    shift $((OPTIND - 1))

    case "$1" in
        "import") OP="import" ;;
        "export") OP="export" ;;
        *) _usage 1 ;;
  esac
fi

[[ -z $OP   ]] && OP="$DEFAULT_OP"

case "$OP" in
    "export") _export_files || _die 1 ;;
    "import") _import_files || _die 1 ;;
esac

_die 0
