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

# prints the kickoff time in UTC, a tab, then the opponent for the first game
# after $2 (the current time), or nothing if there is none. ESPN dates look like
# 2026-09-13T17:00Z and are always the same shape, so comparing them as plain
# strings orders them correctly, and the events list is already in date order.
find_next_game() {
    local schedule="$1" now_utc="$2"
    echo "$schedule" | jq -r --arg now "$now_utc" --arg lions "$LIONS_TEAM_ID" '
        [ (.events // [])[]
          | select(.date > $now)
          | { date: .date,
              opponent: (.competitions[0].competitors[]
                         | select(.team.id != $lions)
                         | .team.displayName) } ]
        | first // empty
        | "\(.date)\t\(.opponent)"'
}

# Turns the time until kickoff into a countdown. Works in epoch seconds so the subtraction never has to deal with calendars or time zones.
countdown_until() {
    local kickoff_utc="$1" seconds_left days hours minutes
    seconds_left=$(( $(date -d "$kickoff_utc" +%s) - $(date +%s) ))
    days=$(( seconds_left / 86400 ))
    hours=$(( (seconds_left % 86400) / 3600 ))
    minutes=$(( (seconds_left % 3600) / 60 ))
    echo "${days}d ${hours}h ${minutes}m"
}

main() {
    if ! command -v jq > /dev/null; then
        echo "Error: jq not installed. install using sudo apt install jq." >&2
        exit 1
    fi

    local schedule next_game kickoff_utc opponent
    schedule=$(fetch_schedule) || exit 1

    next_game=$(find_next_game "$schedule" "$(date -u +"%Y-%m-%dT%H:%MZ")") || {
        echo "Error: ESPN returned data in an unexpected format." >&2
        exit 1
    }

    if [ -z "$next_game" ]; then
        echo "No upcoming Lions games on the schedule. Maybe season is over!"
        exit 0
    fi

    IFS=$'\t' read -r kickoff_utc opponent <<< "$next_game"
    echo "Next game: Detroit Lions vs. $opponent"
    # converts UTC timezone to machine time zone.
    echo "Kickoff:   $(date -d "$kickoff_utc" +"%A, %B %d at %I:%M %p %Z")"
    echo "Countdown: $(countdown_until "$kickoff_utc")"
}


main
