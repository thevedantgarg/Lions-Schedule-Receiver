# Lions Next Game

A Bash script that prints when the Detroit Lions play next, right in your terminal.

## The Problem

I'm a Detroit Lions fan, and I plan my schedule around their games so I'm free to watch them. Every time I want to know when the next game is, I have to open ESPN and dig through the site. I want a simple, fast way to see the Lions' schedule without leaving my terminal.

## How It Works

The script requests the Lions' schedule from ESPN's API, parses the JSON with `jq`, finds the first game that hasn't happened yet, converts the kickoff time to local time, and prints it along with a countdown. If the request fails or no games are left this season, it prints a clear message instead.

![System diagram](docs/VedantGarg.drawio.png)

The [Eisenhower Matrix](docs/CS%20193%20Eisenhower%20Matrix%20(1).pdf) used to scope the MVP is in `docs/`.

## Tech Stack

- **Language:** Bash
- **Tools:** `curl`, `jq`, GNU `date` (Linux or WSL; macOS `date` works differently)
- **Data source:** ESPN's unofficial NFL API 
- **Data storage:** none; the script fetches fresh data on every run

## Setup

1. Clone the repo and enter it:
   ```bash
   git clone https://github.com/thevedantgarg/Lions-Schedule-Receiver
   cd Lions-Schedule-Receiver
   ```
2. Install `jq` if you don't have it:
   ```bash
   sudo apt install jq
   ```

## Usage

```bash
bash lions.sh
```

Example output:

```
Next game: Detroit Lions vs. Atlanta Falcons
Kickoff:   Sunday, December 06 at 01:00 PM EST
Countdown: 6d 21h 42m
```

If the request fails, it prints an error and exits. If there are no upcoming games, it says so.

## Roadmap

Completed:
- Fetch the Lions schedule from ESPN's API with `curl`
- Find the next upcoming game and extract the opponent and kickoff time
- Convert the kickoff time to local time
- Handle failed requests, bad data, and a finished season
- Countdown to kickoff


To be Completed:
- Show the result of the most recent game
- Run automatically every morning with cron

## Demo
[Youtube Link](https://youtu.be/8PREOsaX9rQ)

## Author

Vedant Garg, [github.com/thevedantgarg](https://github.com/thevedantgarg)