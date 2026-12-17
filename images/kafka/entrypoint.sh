#!/bin/sh
set -eu

config_file="${KAFKA_CONFIG_FILE:-/opt/kafka/config/server.properties}"
cluster_id="${KAFKA_CLUSTER_ID:-$(/opt/kafka/bin/kafka-storage.sh random-uuid)}"

/opt/kafka/bin/kafka-storage.sh format \
    --standalone \
    --ignore-formatted \
    --cluster-id "$cluster_id" \
    --config "$config_file"

exec /opt/kafka/bin/kafka-server-start.sh "$config_file" "$@"