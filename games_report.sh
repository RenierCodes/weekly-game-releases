#!/usr/bin/env bash
set -euo pipefail

# Resolve the directory where this script lives so it can find config.env from anywhere
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/config.env"

# 1. Verify config.env exists and load the API key
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "Error: config.env not found. Copy config.env.example to config.env and add your RAWG_API_KEY." >&2
    exit 1
fi

source "$CONFIG_FILE"

if [[ -z "${RAWG_API_KEY:-}" || "$RAWG_API_KEY" == "your_rawg_api_key_here" ]]; then
    echo "Error: RAWG_API_KEY is missing or unset in config.env." >&2
    exit 1
fi

# 2. Verify basic RAWG API connectivity
echo "Testing RAWG API connection..."
TEST_TITLE=$(curl -s "https://api.rawg.io/api/games?key=${RAWG_API_KEY}&page_size=1" | jq -r '.results[0].name // empty')

if [[ -z "$TEST_TITLE" ]]; then
    echo "Error: Failed to retrieve data from RAWG API. Check your key or network connection." >&2
    exit 1
fi

echo "Success! Connected to RAWG API (Sample game: ${TEST_TITLE})"
