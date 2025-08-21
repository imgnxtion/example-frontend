#!/bin/zsh
# shellcheck disable=all

pushd "$(dirname "$0")/.." > /dev/null

set -e

DEFAULT_ALLOWED_PORTS="3000:3001:5000:5173:5174:8000:8080:8081:4200:9229:9222:35729"

check_port_in_use() {
  local port="$1"
  if command -v lsof >/dev/null 2>&1; then
    lsof -iTCP:"$port" -sTCP:LISTEN -P -n >/dev/null 2>&1
  elif command -v ss >/dev/null 2>&1; then
    ss -ltn 2>/dev/null | awk '{print $4}' | grep -E "(:|\.)$port$" >/dev/null 2>&1
  else
    netstat -an 2>/dev/null | grep -E "(:|\.)$port .*LISTEN" >/dev/null 2>&1
  fi
}

get_port_lists() {
  local normalized_allowed="${ALLOWED_PORTS// /:}"
  [[ -z "$normalized_allowed" ]] && normalized_allowed="$DEFAULT_ALLOWED_PORTS"
  
  IFS=':' read -A port_list <<< "$normalized_allowed"
  
  available_ports=()
  used_ports=()
  
  for port in "${port_list[@]}"; do
    [[ -n "$port" ]] && {
      if check_port_in_use "$port"; then
        used_ports+=("$port")
      else
        available_ports+=("$port")
        [[ ${#available_ports[@]} -ge 10 ]] && break
      fi
    }
  done
  
  allowed_list=":${normalized_allowed#:}:"
  allowed_list="${allowed_list%::}:"
}

prompt_for_port() {
  get_port_lists
  
  echo "Scanning ports..."
  [[ ${#used_ports[@]} -gt 0 ]] && echo "Ports in use: ${used_ports[*]}"
  
  if [[ ${#available_ports[@]} -eq 0 ]]; then
    echo "No allowed ports are available!"
    exit 1
  fi
  
  echo "Available ports: ${available_ports[*]}"
  printf "\nEnter port to use: "
  
  select port in "${available_ports[@]}"; do
    [[ -n "$port" ]] && break
    [[ $REPLY == <-> ]] && { port="$REPLY"; break; }
    echo "Invalid selection. Choose a number from the list or type a numeric port."
  done

  if [[ ! $port == <-> ]] || (( port < 1 )) || (( port > 65535 )); then
    echo "Invalid port: $port. Please enter a number between 1 and 65535."
    prompt_for_port
    return
  fi

  if check_port_in_use "$port"; then
    echo "Port $port is already in use. Please choose another."
    prompt_for_port
    return
  fi

  if [[ "$allowed_list" != *":$port:"* ]]; then
    echo "Port $port is not allowed. Try again."
    prompt_for_port
    return
  fi

  export PORT="$port"
  echo "Using port $PORT"
}

prompt_for_port

case "$1" in
  tunnel)
    npm run cf:tunnel:serve &
    sleep 2
    npm run cf:tunnel:open
    ;;
  worker)
    npm run cf:worker:serve
    npm run cf:worker:publish
    ;;
  *)
    echo "Usage: $0 [tunnel|worker]"
    exit 1
    ;;
esac

popd > /dev/null
