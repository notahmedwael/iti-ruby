#!/usr/bin/env ruby
# main.rb
#
# This is the ONLY file in the project allowed to mention concrete
# Handler subclasses by name. EventRouter never does (search
# event_router.rb for "ConsoleHandler", "FileHandler", "SqliteHandler",
# or "SlackHandler" — the result is zero, by design).
#
# Adding a new output means: write a new <Thing>Handler class in
# lib/, require it here, register an instance of it below. Nothing
# in lib/event_router.rb, lib/handler.rb, or any existing handler
# file changes.

require_relative "lib/event"
require_relative "lib/event_router"
require_relative "lib/console_handler"
require_relative "lib/file_handler"
require_relative "lib/sqlite_handler"
require_relative "lib/stats_handler"
# require_relative "lib/slack_handler"   # bonus output — see below

router = EventRouter.new

console_handler = ConsoleHandler.new
file_handler    = FileHandler.new("lifetrack.log")
sqlite_handler  = SqliteHandler.new("lifetrack.db")
stats_handler   = StatsHandler.new   # accumulates only; never prints from the loop

router.register(console_handler)
router.register(file_handler)
router.register(sqlite_handler)
router.register(stats_handler)
# router.register(SlackHandler.new(webhook_url))   # bonus output

EVENT_TYPES = {
  "1" => "WORK",
  "2" => "STUDY",
  "3" => "EXERCISE",
  "4" => "MEAL"
}.freeze

def prompt(label)
  print "#{label}: "
  $stdin.gets.to_s.strip
end

# Show what already exists in the database from previous runs —
# this is the proof that SQLite data survives between runs, not
# just within one process.
past_count = sqlite_handler.count
if past_count > 0
  puts "(#{past_count} event(s) already logged in previous sessions)"
  sqlite_handler.recent(3).each do |row|
    type, description, duration, logged_at = row
    puts "  - [#{logged_at}] #{type} — #{description} (#{duration} min)"
  end
  puts
end

loop do
  puts "=== LifeTrack ==="
  puts "1. Log a work session"
  puts "2. Log a study session"
  puts "3. Log an exercise session"
  puts "4. Log a meal"
  puts "5. Exit"
  puts
  choice = prompt("Choose an option")
  puts

  if choice == "5"
    break
  end

  type = EVENT_TYPES[choice]
  unless type
    puts "Not a valid option, try again.\n\n"
    next
  end

  description = prompt("Description")
  duration_input = prompt("Duration (minutes)")
  puts

  event = Event.new(type: type, description: description, duration: duration_input)
  router.dispatch(event)

  puts "✓ Event logged.\n\n"
end

# Stats summary fires here, on exit, and only here — never inside
# the loop above. This is the one call site for #print_summary in
# the whole program.
stats_handler.print_summary
