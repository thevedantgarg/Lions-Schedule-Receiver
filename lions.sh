#!/bin/bash


# Turns the time until kickoff into "3d 4h 12m" format. works in epoch seconds so no dealing with calendars/timezones
countdown_until() {
    local kickoff_utc="$1" seconds_left days hours minutes
    seconds_left=$(( $(date -d "$kickoff_utc" +%s) - $(date +%s) ))
    days=$(( seconds_left / 86400 ))
    hours=$(( (seconds_left % 86400) / 3600 ))
    minutes=$(( (seconds_left % 3600) / 60 ))
    echo "${days}d ${hours}h ${minutes}m"
}


echo "Countdown: $(countdown_until "$kickoff_utc")"
