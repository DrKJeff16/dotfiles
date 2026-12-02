#
# $ENV_D/cargo.bash
#

# shellcheck disable=SC1090

! _cmd 'cargo' 'rustc' && return

[[ -d "$HOME/.cargo/bin" ]] && __append2path "$HOME/.cargo/bin"

COMP_PATH="$(rustc --print sysroot)/etc/bash_completion.d/cargo"
[[ -r ${COMP_PATH}   ]] && . "${COMP_PATH}"

unset COMP_PATH
