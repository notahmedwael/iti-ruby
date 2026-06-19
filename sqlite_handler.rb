# sqlite_handler.rb
#
# Third output. Does exactly one thing: persist the event to a
# SQLite database file on disk. Because the data lives in a file
# on disk (not in memory), past sessions are visible on the very
# next run of the program — that's the hard constraint this output
# has to satisfy, and it falls out naturally from using a real file
# rather than an in-process store.
#
# Schema is created once if missing, then every #handle call is a
# single INSERT. No knowledge of the console or the log file exists
# here, and the router never has to know SQLite is involved at all.

require_relative "handler"
require "sqlite3"

class SqliteHandler < Handler
  def initialize(path = "lifetrack.db")
    @db = SQLite3::Database.new(path)
    @db.execute(<<~SQL)
      CREATE TABLE IF NOT EXISTS events (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        type        TEXT NOT NULL,
        description TEXT NOT NULL,
        duration    INTEGER NOT NULL,
        logged_at   TEXT NOT NULL
      )
    SQL
  end

  def handle(event)
    @db.execute(
      "INSERT INTO events (type, description, duration, logged_at) VALUES (?, ?, ?, ?)",
      [event.type, event.description, event.duration, event.timestamp.to_s]
    )
  end

  # Used by the entry point to show "past sessions visible on next
  # startup" — reading is a separate concern from the write path
  # above, but living in the same class is fine here since both are
  # about the single responsibility "talk to the events table".
  def recent(limit = 5)
    @db.execute(
      "SELECT type, description, duration, logged_at FROM events ORDER BY id DESC LIMIT ?",
      [limit]
    )
  end

  def count
    @db.execute("SELECT COUNT(*) FROM events").first.first
  end
end
