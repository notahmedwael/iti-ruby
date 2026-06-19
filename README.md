# LifeTrack

A CLI tool for logging life events (work, study, exercise, meals) that fans
each event out to multiple independent outputs through an Observer +
Strategy pipeline.

## Setup

```bash
gem install sqlite3
ruby main.rb
```

No other gems required (stdlib `net/http`, `json`, `uri` cover the bonus
Slack output).

## Architecture

- `lib/event.rb` — plain data object, no behavior beyond holding/formatting its fields
- `lib/handler.rb` — the abstract `Handler` interface (one method: `handle(event)`)
- `lib/event_router.rb` — the Observer subject; dispatches to every registered handler, never references a concrete handler class
- `lib/console_handler.rb` — prints to terminal
- `lib/file_handler.rb` — appends to `lifetrack.log`
- `lib/sqlite_handler.rb` — **third output**: persists to `lifetrack.db`, survives between runs
- `lib/stats_handler.rb` — accumulates in memory, prints summary only on exit (never from the menu loop)
- `lib/slack_handler.rb` — **bonus output**: posts to a Slack webhook
- `main.rb` — the only file that wires concrete handlers into the router

## Outputs registered

1. Console (terminal print)
2. File (`lifetrack.log`)
3. SQLite (`lifetrack.db`) — chosen third output; data visible on next startup
4. Stats summary — fires once, on exit only
5. Slack (bonus) — commented out by default since it needs a real webhook URL; uncomment the two marked lines in `main.rb` and supply your webhook URL to enable

## SOLID Self-Check

- [x] **S** — `ConsoleHandler` has no file I/O. `FileHandler` has no console output. `EventRouter` has no menu logic — that lives entirely in `main.rb`.
- [x] **O** — The third output (`SqliteHandler`) and the bonus output (`SlackHandler`) were each added by creating one new file. `event_router.rb` was never opened to add either.
- [x] **L** — Any handler in the registered list can be swapped for another (e.g. swap `ConsoleHandler` for `SqliteHandler` in the registration order) and `EventRouter#dispatch` still works with no changes, because both only need to respond to `handle(event)`.
- [x] **I** — `Handler` defines exactly one method. No handler is forced to implement anything it doesn't use.
- [x] **D** — `grep -E "ConsoleHandler|FileHandler|SqliteHandler|SlackHandler|StatsHandler" lib/event_router.rb` returns zero matches.

## Bonus — The Architect's Test

See `ARCHITECTS_TEST_ANSWERS.md` for the written predictions made *before*
`slack_handler.rb` was implemented, plus confirmation that only `main.rb`
needed editing to wire it in — `event_router.rb` and `handler.rb` were
untouched.
