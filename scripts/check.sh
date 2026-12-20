#!/usr/bin/env bash
set -euo pipefail

ip=$(terraform -chdir=terraform output -raw vm_public_ip)
domain=$(terraform -chdir=terraform output -raw domain)
zone=${domain#files.}

yc dns zone list-records "${zone%%.*}" | grep -F "$domain." | grep -w A | grep -F "$ip"
resolved=$(dig +short "$domain" A)
printf 'DNS %s → %s\n' "$domain" "$resolved"
# dig и приложения на macOS могут использовать разные кэши.
client_ip=$(python3 -c 'import socket, sys; print(socket.gethostbyname(sys.argv[1]))' "$domain")
if [[ "$resolved" != "$ip" || "$client_ip" != "$ip" ]]; then
    echo "Ожидается $ip, dig вернул $resolved, система вернула $client_ip." >&2
    echo "Проверьте DNS и повторите проверку после обновления кэша." >&2
    exit 1
fi

for host in "$domain" "$ip"; do
    url="http://$host/"
    code=$(curl -sSI --max-time 15 -o /dev/null -w '%{http_code}' "$url")
    echo "$url → HTTP $code"
    if [[ "$code" != 200 && "$code" != 302 ]]; then
        exit 1
    fi

    html=$(curl -fsSL --max-time 30 --proto-redir '=http' "$url")
    if ! grep -qi 'id="body-login"' <<< "$html"; then
        echo "Не найдена страница входа Nextcloud для $host" >&2
        exit 1
    fi
done
