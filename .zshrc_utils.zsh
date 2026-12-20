# Functions
xpsread() {
    if [ -z "$1" ]; then
        echo "Usage: xpsread <filename>.xps"
        return 1
    fi

    unzip -l "$1" 2>/dev/null | grep -o 'Documents/.*\.fpage' | sort -V | while read -r page; do
        unzip -p "$1" "$page" 2>/dev/null | grep -oP 'UnicodeString="\K[^"]+'
    done
}

wgkeygen() {
  if [[ -z "$1" ]]; then
    echo "Usage: wgkeygen NAME" >&2
    return 1
  fi

  local name="$1"
  wg genkey | tee "${name}.pri" | wg pubkey > "${name}.pub"
}

awgkeygen() {
  if [[ -z "$1" ]]; then
    echo "Usage: awgkeygen NAME" >&2
    return 1
  fi

  local name="$1"
  awg genkey | tee "${name}.pri" | awg pubkey > "${name}.pub"
}

wgre() {
  if [[ -z "$1" ]]; then
    echo "Usage: wgre NAME" >&2
    return 1
  fi

  local name="$1"
  wg-quick down "${name}" && wg-quick up "${name}"
}

awgre() {
  if [[ -z "$1" ]]; then
    echo "Usage: awgre NAME" >&2
    return 1
  fi

  local name="$1"
  awg-quick down "${name}" && awg-quick up "${name}"
}

ssh-host-fingerprints() {
  for key in /etc/ssh/ssh_host_*_key.pub; do
    ssh-keygen -lf "$key"
  done
}

rmdir-progress() {
  if (( $# != 1 )); then
    print -u2 "Usage: rmdir_progress DIRECTORY"
    return 2
  fi

  local target=$1
  if [[ ! -d "$target" || -L "$target" ]]; then
    print -u2 "Error: target must be a directory, not a file or symlink."
    return 1
  fi

  if [[ "$target" == "/" || "$target" == "." || "$target" == ".." ]]; then
    print -u2 "Error: refusing to remove this directory."
    return 1
  fi

  local count
  count=$(find "$target" -print | wc -l | tr -d '[:space:]')
  rm -rfv -- "$target" | pv -l -s "$count" > /dev/null
}

install-service() {
  if (( $# != 1 )) || [[ ! -f "$1" ]]; then
    print -u2 "Usage: install_service /path/to/service-file.service"
    return 1
  fi

  local service_name="${1:t}"
  sudo cp "$1" "/etc/systemd/system/$service_name" &&
    sudo systemctl daemon-reload
}

docker-publish() {
  if (( $# < 2 )); then
    print -u2 "Usage: docker-publish <built-image:tag> <tag> [tag ...]"
    return 2
  fi

  local source="$1"
  shift

  local last_component="${source##*/}"
  if [[ "$last_component" != *:* ]]; then
    print -u2 "Error: source image must include a tag, for example image:v1"
    return 2
  fi

  local repository="${source%:*}"
  if ! docker image inspect "$source" >/dev/null 2>&1; then
    print -u2 "Error: local image not found: $source"
    return 1
  fi

  local tag

  for tag in "$@"; do
    print -- "Tagging ${repository}:${tag}"
    docker tag "$source" "${repository}:${tag}" || return 1
  done

  for tag in "$@"; do
    print -- "Pushing ${repository}:${tag}"
    docker push "${repository}:${tag}" || return 1
  done
}

nvim-dir() {
  # Exactly one argument that is a directory: open it as the project root
  if [ "$#" -eq 1 ] && [ -d "$1" ]; then
    (cd -- "$1" && command nvim .)
  else
    command nvim "$@"
  fi
}

# Aliases
alias awgup='awg-quick up'
alias awgdn='awg-quick down'
alias wgup='wg-quick up'
alias wdn='wg-quick down'
alias sct='systemctl'
alias nvim='nvim-dir'
alias nv='nvim-dir'

