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

# 3. Calculate rolling 7-day release window (macOS BSD date with GNU/Linux fallback)
START_DATE=$(date +%Y-%m-%d)
END_DATE=$(date -v+7d +%Y-%m-%d 2>/dev/null || date -d "+7 days" +%Y-%m-%d)

echo "Checking releases from ${START_DATE} to ${END_DATE}..."

# 4. Query RAWG API for upcoming releases on Xbox Series X|S and Nintendo Switch
PLATFORMS="186,7"
API_URL="https://api.rawg.io/api/games?key=${RAWG_API_KEY}&dates=${START_DATE},${END_DATE}&platforms=${PLATFORMS}&ordering=released"

echo "Fetching upcoming games..."
RAW_RESPONSE=$(curl -s "$API_URL")

# Temporary verification: confirm matching releases are returned
GAME_COUNT=$(echo "$RAW_RESPONSE" | jq -r '.count // 0')
echo "Found ${GAME_COUNT} scheduled release(s) for this week."
