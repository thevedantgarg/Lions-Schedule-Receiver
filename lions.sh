#!/bin/bash
# lions.sh - prints the Detroit Lions' next game: opponent and local kickoff time.

SCHEDULE_URL="https://site.api.espn.com/apis/site/v2/sports/football/nfl/teams/8/schedule"

# Returns the raw schedule JSON on stdout. Returns 1 instead of exit.
fetch_schedule() {
    local response
    # -f makes curl fail on HTTP errors (404, 500) instead of handing us an error page
    if ! response=$(curl -sf "$SCHEDULE_URL"); then
        echo "Error: could not get the schedule from ESPN. Check your connection and try again." >&2
        return 1
    fi
    echo "$response"
}

# Prints one line per lions game: the kickoff time in utc, a tab, then the opponent.
list_games() {
    local schedule="$1"
    echo "$schedule" | jq -r --arg lions "$LIONS_TEAM_ID" '	
        .events[]
        | "\(.date)\t" + (.competitions[0].competitors[]
                          | select(.team.id != $lions)
                          | .team.displayName)'
}

main() {
    local schedule
    schedule=$(fetch_schedule) || exit 1
    list_games "$schedule"
}

main
