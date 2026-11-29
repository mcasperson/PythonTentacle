#!/bin/bash
set -e

CONFIG_PATH="/etc/octopus/Tentacle/tentacle-Tentacle.config"

# Deployment target settings (override with environment variables at runtime)
OCTOPUS_ENVIRONMENT="${OCTOPUS_ENVIRONMENT:-Development}"
OCTOPUS_ROLE="${OCTOPUS_ROLE:-webapp}"
OCTOPUS_TARGET_NAME="${OCTOPUS_TARGET_NAME:-TestTarget}"

# 1. Dynamically configure and register the tentacle if no config file exists yet
if [ ! -f "$CONFIG_PATH" ]; then
    echo "Configuring new Octopus Tentacle instance..."
    /opt/octopus/tentacle/Tentacle create-instance --instance "Tentacle" --config "$CONFIG_PATH"
    /opt/octopus/tentacle/Tentacle new-certificate --instance "Tentacle" --if-blank
    /opt/octopus/tentacle/Tentacle configure --instance "Tentacle" --app "/home/Octopus/Applications" --noListen "True" --reset-trust

    echo "Registering deployment target with Octopus Server..."
    /opt/octopus/tentacle/Tentacle register-with \
        --instance "Tentacle" \
        --server "https://mattc.octopus.app" \
        --name "${OCTOPUS_TARGET_NAME}" \
        --comms-style "TentacleActive" \
        --server-comms-port "10943" \
        --apiKey "${OCTOPUS_API_KEY}" \
        --space "Scratchpad" \
        --environment "${OCTOPUS_ENVIRONMENT}" \
        --role "${OCTOPUS_ROLE}" \
        --force
fi

# 2. Run the Tentacle in the foreground so the systemd service stays active
echo "Starting Octopus Tentacle deployment target agent..."
exec /opt/octopus/tentacle/Tentacle run --instance "Tentacle" --noninteractive
