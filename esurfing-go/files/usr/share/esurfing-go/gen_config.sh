#!/bin/sh

set -e

OUTPUT_PATH="${1:-/var/etc/esurfing-go/config.json}"
CONFIG_NAME="esurfing-go"
GLOBAL_CHECK_INTERVAL="10000"
GLOBAL_RETRY_INTERVAL="10000"
ENABLED_ACCOUNTS=0
JSON_ITEMS=""

. /lib/functions.sh
. /usr/share/libubox/jshn.sh

config_load "$CONFIG_NAME"

config_get_bool SERVICE_ENABLED main enabled 0
[ "$SERVICE_ENABLED" -eq 1 ] || {
	echo "service is disabled" >&2
	exit 1
}

config_get GLOBAL_CHECK_INTERVAL main check_interval 10000
config_get GLOBAL_RETRY_INTERVAL main retry_interval 10000

append_account() {
	local section="$1"
	local enabled username password bind_interface dns_address check_interval retry_interval

	config_get_bool enabled "$section" enabled 1
	[ "$enabled" -eq 1 ] || return 0

	config_get username "$section" username ""
	config_get password "$section" password ""

	[ -n "$username" ] && [ -n "$password" ] || return 0

	config_get bind_interface "$section" bind_interface ""
	config_get dns_address "$section" dns_address ""
	config_get check_interval "$section" check_interval ""
	config_get retry_interval "$section" retry_interval ""

	[ -n "$check_interval" ] || check_interval="$GLOBAL_CHECK_INTERVAL"
	[ -n "$retry_interval" ] || retry_interval="$GLOBAL_RETRY_INTERVAL"

	json_init
	json_add_string username "$username"
	json_add_string password "$password"
	json_add_int check_interval "$check_interval"
	json_add_int retry_interval "$retry_interval"
	json_add_string bind_interface "$bind_interface"
	json_add_string dns_address "$dns_address"

	if [ -n "$JSON_ITEMS" ]; then
		JSON_ITEMS="$JSON_ITEMS,$(json_dump)"
	else
		JSON_ITEMS="$(json_dump)"
	fi

	ENABLED_ACCOUNTS=$((ENABLED_ACCOUNTS + 1))
}

config_foreach append_account account

[ "$ENABLED_ACCOUNTS" -gt 0 ] || {
	echo "no enabled account configured" >&2
	exit 1
}

mkdir -p "$(dirname "$OUTPUT_PATH")"
printf '[%s]\n' "$JSON_ITEMS" > "$OUTPUT_PATH"
