if_inet_addr() {
    [[ $# -ne 1 ]] && echo "Usage: if_inet_addr IFNAME" && return 1
    ip address show $1 | sed -n 's/    inet \([^ /]\+\).*/\1/p'
}

docker_proxied_restart() {
    local host_ip=$(if_inet_addr enp0s3)
    systemctl --user set-environment HTTP_PROXY=http://${host_ip}:3128 HTTPS_PROXY=http://${host_ip}:3128
    systemctl --user daemon-reload
    systemctl --user restart docker
}

docker_proxied_build() {
    local host_ip=$(if_inet_addr enp0s3)
    docker build --build-arg=http_proxy="http://${host_ip}:3128" --build-arg=https_proxy="http://${host_ip}:3128" $*
}

docker_proxied_buildx() {
    local host_ip=$(if_inet_addr enp0s3)
    docker buildx build --build-arg=http_proxy="http://${host_ip}:3128" --build-arg=https_proxy="http://${host_ip}:3128" $*
}

jqdotted() {
    jq 'paths(scalars) as $p | $p + [getpath($p)] | join(".")' $1
}

which () {
    if [ "$(uname)" == "Darwin" ]; then
        /usr/bin/which "$@"
    else
        local which_path
        if [ "$(lsb_release --id --short)" == "Debian" ]; then
            which_path=/usr/bin/which.gnu
        else
            which_path=/usr/bin/which
        fi

        declare -f | "$which_path" --tty-only --read-alias --read-functions --show-tilde --show-dot "$@"
    fi
}

path_prepend() {
    if [ -d "$1" ]; then
        PATH=${PATH//":$1:"/:} #delete all instances in the middle
        PATH=${PATH/%":$1"/} #delete any instance at the end
        PATH=${PATH/#"$1:"/} #delete any instance at the beginning
        PATH="$1${PATH:+":$PATH"}" #prepend $1 or if $PATH is empty set to $1
    fi
}

gg () {
    git grep "$@"
}

ggpy () {
    git grep "$@" -- '*.py'
}

ggi18n () {
    git grep "$@" -- '*/i18n/locales/*'
}

rgd () {
    rg --json -C 2 "$@" | delta
}

rgu () {
    # Search within any files (unrestricted)
    rg --no-ignore --hidden "$@"
}

fzfu () {
    # Search for any files (unrestricted)
    FZF_DEFAULT_COMMAND="fd --no-ignore --hidden" fzf "$@"
}

resolve_python_path () {
  python_dotted_path="$1"
  # Replace all dots with slashes
  candidate_path=${python_dotted_path//./\/}

  while [[ -n "$candidate_path" ]]; do
    # Map lines into an array to decide what to do depending on the number of resolved paths
    mapfile -t result < <(fd --full-path "$candidate_path")
    case "${#result[@]}" in
    "0")
      # The given path might have an object name at the end, let us skip it.
      candidate_path=${candidate_path%/*}
      continue
      ;;
    "1")
      # Our candidate path matched an actual filesystem path!
      echo "${result[0]}"
      ;;
    *)
      # Too many
      echo "${result[0]}"
      ;;
    esac
    break
  done
}

nvimp () {
  resolved_python_path="""$(resolve_python_path "$1")"""
  nvim "$resolved_python_path"
}

function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

function emoji() {
  local emoji_db_path=~/.local/share/emoji-index/emojis.txt
  [ ! -d "$(dirname "$emoji_db_path")" ] && mkdir --parents "$(dirname "$emoji_db_path")"
  [ ! -f "$emoji_db_path" ] && curl -fL -o "$emoji_db_path" https://raw.githubusercontent.com/11xx/emoji-index/master/emojis.txt
  line=$(fzf < "$emoji_db_path") && printf '%s' "${line%% |*}" | wl-copy
}
