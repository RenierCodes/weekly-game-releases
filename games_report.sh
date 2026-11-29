#!/usr/bin/env bash
set -euo pipefail

# Ensure Homebrew paths (Apple Silicon & Intel) are available during unattended cron runs
export PATH="/opt/homebrew/bin:/usr/local/bin:${PATH}"

# Resolve the directory where this script lives so it can find config.env and write reports from anywhere
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_PATH="${SCRIPT_DIR}/$(basename "${BASH_SOURCE[0]}")"
CONFIG_FILE="${SCRIPT_DIR}/config.env"
OUTPUT_FILE="${SCRIPT_DIR}/upcoming_releases.txt"
CRON_LOG="${SCRIPT_DIR}/cron.log"

# Optional CLI flags to install or remove the weekly Monday 9:00 AM cron job
CRON_SCHEDULE="0 9 * * 1"
CRON_CMD="${CRON_SCHEDULE} \"${SCRIPT_PATH}\" >> \"${CRON_LOG}\" 2>&1"

if [[ "${1:-}" == "--install-cron" ]]; then
    EXISTING_CRON=$(crontab -l 2>/dev/null || true)
    if printf '%s\n' "$EXISTING_CRON" | grep -Fq "$SCRIPT_PATH"; then
        echo "Weekly cron job is already installed:"
        printf '%s\n' "$EXISTING_CRON" | grep -F "$SCRIPT_PATH"
        exit 0
    fi
    {
        printf '%s\n' "$EXISTING_CRON"
        echo "$CRON_CMD"
    } | sed '/^$/d' | crontab -
    echo "Installed weekly cron job (runs Mondays at 9:00 AM):"
    echo "  $CRON_CMD"
    exit 0
elif [[ "${1:-}" == "--remove-cron" ]]; then
    EXISTING_CRON=$(crontab -l 2>/dev/null || true)
    printf '%s\n' "$EXISTING_CRON" | grep -Fv "$SCRIPT_PATH" | crontab -
    echo "Removed weekly cron job for ${SCRIPT_PATH}."
    exit 0
fi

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

# 2. Calculate rolling 7-day release window (macOS BSD date with GNU/Linux fallback)
START_DATE=$(date +%Y-%m-%d)
END_DATE=$(date -v+7d +%Y-%m-%d 2>/dev/null || date -d "+7 days" +%Y-%m-%d)

echo "Checking releases from ${START_DATE} to ${END_DATE}..."

# 3. Query RAWG API for upcoming releases on Xbox Series X|S and Nintendo Switch
PLATFORMS="186,7"
API_URL="https://api.rawg.io/api/games?key=${RAWG_API_KEY}&dates=${START_DATE},${END_DATE}&platforms=${PLATFORMS}&ordering=released"

echo "Fetching upcoming games..."

# Capture both response body and trailing HTTP status code
FULL_RESPONSE=$(curl -sS -w "\n%{http_code}" "$API_URL") || {
    echo "Error: Network failure while attempting to reach RAWG API." >&2
    exit 1
}

HTTP_STATUS=$(printf '%s\n' "$FULL_RESPONSE" | tail -n 1)
RAW_RESPONSE=$(printf '%s\n' "$FULL_RESPONSE" | sed '$d')

# 4. Validate HTTP 200 status and JSON integrity
if [[ "$HTTP_STATUS" -ne 200 ]]; then
    echo "Error: RAWG API returned HTTP status ${HTTP_STATUS}." >&2
    exit 1
fi

if ! printf '%s' "$RAW_RESPONSE" | jq -e . >/dev/null 2>&1; then
    echo "Error: Received malformed or invalid JSON from RAWG API." >&2
    exit 1
fi

# API connection check
GAME_COUNT=$(printf '%s' "$RAW_RESPONSE" | jq -r '.count // 0')
echo "Success (HTTP 200, valid JSON): Found ${GAME_COUNT} scheduled release(s)."

# 5. Parse JSON payload into a pipe-delimited stream (Title|Release Date|Platforms)
PARSED_GAMES=$(printf '%s' "$RAW_RESPONSE" | jq -r '
  .results[] |
  [
    .name,
    (.released // "TBA"),
    ([.platforms[]?.platform | select(.id == 186 or .id == 7) | .name] | join(", "))
  ] | join("|")
')


# 6. Check if any releases were found; format table and write report to stdout & file
REPORT_HEADER="=== Weekly Video Game Releases (${START_DATE} to ${END_DATE}) ==="

if [[ -z "$PARSED_GAMES" ]]; then
    {
        echo "$REPORT_HEADER"
        echo "No scheduled releases found for Xbox Series X|S or Nintendo Switch in this window."
    } | tee "$OUTPUT_FILE"
    echo ""
    echo "Report saved to ${OUTPUT_FILE}"
    exit 0
fi

TABLE_DATA=$(printf "GAME TITLE|RELEASE DATE|PLATFORMS\n----------|------------|---------\n%s\n" "$PARSED_GAMES" | column -t -s '|')

{
    echo "$REPORT_HEADER"
    echo ""
    echo "$TABLE_DATA"
} | tee "$OUTPUT_FILE"

echo ""
echo "Report saved to ${OUTPUT_FILE}"
