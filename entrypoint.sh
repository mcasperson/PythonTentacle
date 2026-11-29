#!/bin/bash
set -e

CONFIG_PATH="/etc/octopus/Tentacle/tentacle-Tentacle.config"

# Worker settings (override with environment variables at runtime)
OCTOPUS_SERVER_URL="${OCTOPUS_SERVER_URL:-http://localhost}"
OCTOPUS_SPACE="${OCTOPUS_SPACE:-Default}"
OCTOPUS_WORKER_POOL="${OCTOPUS_WORKER_POOL:-Default}"
OCTOPUS_WORKER_NAME="${OCTOPUS_WORKER_NAME:-TestWorker}"

# 1. Dynamically configure and register the tentacle if no config file exists yet
if [ ! -f "$CONFIG_PATH" ]; then
    echo "Configuring new Octopus Tentacle instance..."
    /opt/octopus/tentacle/Tentacle create-instance --instance "Tentacle" --config "$CONFIG_PATH"
    /opt/octopus/tentacle/Tentacle new-certificate --instance "Tentacle" --if-blank
    /opt/octopus/tentacle/Tentacle configure --instance "Tentacle" --app "/home/Octopus/Applications" --noListen "True" --reset-trust
    
    echo "Registering worker with Octopus Server..."
    /opt/octopus/tentacle/Tentacle register-worker \
        --instance "Tentacle" \
        --server "${OCTOPUS_SERVER_URL}" \
        --name "${OCTOPUS_WORKER_NAME}" \
        --comms-style "TentacleActive" \
        --server-comms-port "10943" \
        --apiKey "${OCTOPUS_API_KEY}" \
        --space "${OCTOPUS_SPACE}" \
        --workerpool "${OCTOPUS_WORKER_POOL}" \
        --force
fi

# 2. Run the Tentacle in the foreground so the systemd service stays active
echo "Starting Octopus Tentacle worker agent..."
exec /opt/octopus/tentacle/Tentacle run --instance "Tentacle" --noninteractive
