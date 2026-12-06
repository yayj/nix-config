AM_SOCK="${HOME}/.ssh/am.sock"
if [[ -S "${AM_SOCK}" ]]; then
  export SSH_AUTH_SOCK="${AM_SOCK}"

  AM_PID=`cat "${HOME}/.ssh/am.pid" 2>/dev/null`
  if ps -p "${AM_PID}" >/dev/null 2>&1; then
    kill -HUP ${AM_PID}
  fi
  unset AM_PID
fi
unset AM_SOCK

if (( $+commands[gpg-connect-agent] )); then
  gpg-connect-agent -q /bye
  export GPG_TTY="$(tty)"
  if [[ ! -S "${SSH_AUTH_SOCK}" ]]; then
    export SSH_AUTH_SOCK="${HOME}/.gnupg/S.gpg-agent.ssh"
  fi
fi

fastfetch
