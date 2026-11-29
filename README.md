# Weekly Video Game Release Tracker

An automated Unix command-line tool built for CS 193 that queries the RAWG Video Games Database API to generate weekly release reports for Xbox Series X/S and Nintendo platforms.

---

## 1. Project Goal

The goal of this project is to create an automated, terminal-native pipeline that tracks upcoming video game releases without requiring manual web browsing on dynamic or ad-heavy sites. The script dynamically determines the upcoming week's calendar window, queries the RAWG REST API for specified gaming platforms (Xbox and Nintendo), parses the returned JSON payload, and formats the output into a clean, human-readable terminal report.

---

## 2. Tech Stack

- **Scripting Language:** Bash (`/usr/bin/env bash`)
- **API & Data Source:** [RAWG Video Games Database API](https://rawg.io/apidocs) (RESTful HTTPS endpoints returning JSON)
- **JSON Processing:** `jq` (Command-line JSON parser used to filter arrays and extract metadata)
- **Unix Utilities:**
  - `curl` (HTTP requests and data fetching)
  - `date` (Dynamic rolling 7-day calendar window calculation)
  - `column` (Tabular column formatting for terminal display)
  - Redirection operators (`>`, `>>`) and `tee` (Logging output to persistent text files)
- **Automation / Scheduling (Future):** `cron` (`crontab`) for weekly automated runs

---

## 3. MVP Scope

The Minimum Viable Product (MVP) covers the essential end-to-end data pipeline:
1. **Dynamic Date Math:** Automatically calculates the current date (`START_DATE`) and the date 7 days out (`END_DATE`) using the system `date` tool.
2. **API Data Retrieval:** Sends authenticated GET requests via `curl` to the RAWG API filtered by date range and console platform IDs.
3. **JSON Parsing & Extraction:** Uses `jq` to traverse the JSON response and extract game titles, release dates, and platform tags into a pipe-delimited stream.
4. **Formatted Terminal Display:** Pipes raw output through `column -t -s '|'` to output an aligned table in standard output (`stdout`).
5. **Local Report Generation:** Saves the formatted weekly release list into a local file (`upcoming_releases.txt`).

---

## 4. Future Plans (Post-MVP / "Schedule" Quadrant)

Features planned for subsequent iterations (V2.0+) include:
- [IMPLEMENTED] **Automated Scheduling:** Setting up a weekly `cron` job to execute the script every Monday morning unattended.
- **Desktop Notifications:** Triggering system popups (using `osascript` on macOS or `notify-send` on Linux) to notify when a new report is generated.
- **Dynamic Platform Flags:** Adding CLI arguments (e.g., `-p xbox`, `-p nintendo`, `-p all`) so users can filter consoles at runtime.
- **Extended Metadata:** Expanding parsed fields to display genres, Metacritic scores, and developer studios.

---

## 5. Setup & Execution

### Prerequisites
- Bash (v4.0+)
- `curl`
- `jq` (`brew install jq` on macOS or `sudo apt install jq` on Linux)

### Running the Script
```bash
# 1. Clone the repository
git clone https://github.com/RenierCodes/weekly-game-releases.git
cd weekly-game-releases

# 2. Configure your API key
cp config.env.example config.env
# Add your RAWG API key to config.env

# 3. Make the script executable and run it
chmod +x games_report.sh
./games_report.sh

# 4. (Optional) Enable automated weekly runs every Monday at 9:00 AM
./games_report.sh --install-cron
```
