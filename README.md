# Weekly Video Game Release Tracker

An automated Unix command-line tool built for CS 19300 that queries the RAWG Video Games Database API to generate weekly release reports for Xbox Series X/S and Nintendo Switch platforms.

## The Problem

Keeping track of upcoming video game releases across multiple consoles typically requires manually checking ad-heavy gaming sites, storefronts, or scattered release calendars every week. The aim of this project is to replace manual web browsing with a fast, automated, terminal-native pipeline that calculates the upcoming 7-day release window, fetches verified release schedules for Xbox Series X/S and Nintendo Switch, and outputs a clean, readable report on demand or on an automated weekly schedule.

## How It Works

When executed, `games_report.sh` validates the local environment and loads the user's `RAWG_API_KEY` from `config.env`. It dynamically calculates a rolling 7-day window (`START_DATE` to `END_DATE`) and sends an authenticated HTTPS `GET` request via `curl` to the RAWG API filtered by date range and console platform IDs (`186` for Xbox Series S/X, `7` for Nintendo Switch). After verifying an `HTTP 200` status and valid JSON structure, `jq` extracts each game's title, release date, and filtered platform tags into a pipe-delimited stream. Finally, `column` aligns the rows into a formatted table and `tee` writes the report simultaneously to standard output and `upcoming_releases.txt`.

![System Architecture Diagram](docs/"project flowchart.drawio.png")

## Tech Stack

- **Language:** Bash (`/usr/bin/env bash`)
- **Libraries & CLI Utilities:**
  - `curl` — Sends HTTPS `GET` requests to the RAWG REST API and captures HTTP status codes
  - `jq` — Validates JSON integrity and filters nested platform arrays into pipe-delimited rows
  - `date` — Calculates the rolling 7-day calendar window (supports both macOS BSD `date` and GNU `date`)
  - `column` — Formats pipe-delimited output into an aligned terminal table
  - `tee` — Streams output simultaneously to `stdout` and local storage
- **External Tools & Services:**
  - [RAWG Video Games Database API](https://rawg.io/apidocs) — External RESTful data source for upcoming release dates and platform metadata
  - `cron` (`crontab`) — Schedules automated weekly background execution every Monday at 9:00 AM
- **Data Storage:**
  - `config.env` — Local untracked environment file storing `RAWG_API_KEY`
  - `upcoming_releases.txt` — Generated plain-text weekly release report
  - `cron.log` — Background execution log for scheduled `cron` runs

## Setup & Execution

### Prerequisites

- Bash (v4.0+)
- `curl`
- `jq` (`brew install jq` on macOS or `sudo apt install jq` on Linux)
- A free API key from [RAWG API Docs](https://rawg.io/apidocs)

### Installation & Running

```bash
# 1. Clone the repository
git clone https://github.com/RenierCodes/weekly-game-releases.git
cd weekly-game-releases

# 2. Configure your API key
cp config.env.example config.env
# Open config.env and replace your_rawg_api_key_here with your actual RAWG API key

# 3. Make the script executable and run it
chmod +x games_report.sh
./games_report.sh

# 4. (Optional) Enable or disable automated weekly runs every Monday at 9:00 AM
./games_report.sh --install-cron
./games_report.sh --remove-cron
```

### Example Input & Output

**Example Command (Input):**
```bash
./games_report.sh
```

**Example Terminal & `upcoming_releases.txt` Output:**
```text
Checking releases from 2026-11-28 to 2026-12-05...
Fetching upcoming games...
Success (HTTP 200, valid JSON): Found 2 scheduled release(s).

=== Weekly Video Game Releases (2026-11-28 to 2026-12-05) ===

GAME TITLE             RELEASE DATE  PLATFORMS
----------             ------------  ---------
Cronos: Lazarus        2026-12-03    Xbox Series S/X
Rayman Legends Retold  2026-12-03    Xbox Series S/X

Report saved to /Users/reniervaldesjr/weekly-game-releases/upcoming_releases.txt
```

## Roadmap

### Completed
- [x] Initialize repository structure, `.gitignore`, and `config.env.example` template
- [x] Implement environment validation and secure `RAWG_API_KEY` loading
- [x] Build cross-platform rolling 7-day date calculation (`macOS` BSD & `Linux` GNU `date`)
- [x] Query RAWG API with `curl` and validate `HTTP 200` responses and JSON integrity
- [x] Parse JSON results with `jq` into a pipe-delimited stream filtered for Xbox Series X/S and Nintendo Switch
- [x] Format aligned table output with `column`, handle 0-release windows, and save reports to `upcoming_releases.txt`
- [x] Implement automated weekly `cron` scheduling via `--install-cron` and `--remove-cron` flags

### Future Iterations (V2.0+)
- [ ] **Desktop Notifications:** Trigger system popups (`osascript` on macOS or `notify-send` on Linux) when a new weekly report is generated
- [ ] **Dynamic Platform Flags:** Add CLI flags (e.g., `-p xbox`, `-p nintendo`, `-p all`) to filter consoles at runtime
- [ ] **Extended Metadata:** Include game genres, Metacritic scores, and publisher/developer names in the report table

## Demo

- [CS 19300 Video Walkthrough](placeholder video link) *(Link to be updated upon final upload)*
