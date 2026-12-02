! _cmd 'nproc' && return

NPROC="$(nproc)"
MAKEFLAGS="-j${NPROC} -l$((NPROC + 1))"

export MAKEFLAGS NPROC
