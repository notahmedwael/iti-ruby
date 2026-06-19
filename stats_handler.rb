# stats_handler.rb
#
# A StatsHandler still receives every dispatched event like any
# other handler (that's how it stays in sync) — but it never prints
# anything during the menu loop. It only accumulates. The actual
# summary is printed by a separate #print_summary method that ONLY
# the entry point's exit path calls. The menu loop in main.rb never
# calls it; only the "Exit" branch does.
#
# This is the part of the brief worth being careful about: it would
# be easy to accidentally call print_summary after every dispatch,
# which would violate "the menu loop must not call it". Keeping
# accumulation and reporting as two separate methods is what makes
# that violation impossible by construction rather than by discipline.

require_relative "handler"

class StatsHandler < Handler
  def initialize
    @counts    = Hash.new(0)
    @durations = Hash.new(0)
  end

  def handle(event)
    @counts[event.type]    += 1
    @durations[event.type] += event.duration
  end

  def print_summary
    total_events = @counts.values.sum
    total_minutes = @durations.values.sum

    puts "\n=== Session Summary ==="
    if total_events.zero?
      puts "No events logged this session."
    else
      @counts.each_key do |type|
        puts "#{type}: #{@counts[type]} event(s), #{@durations[type]} min"
      end
      puts "------------------------"
      puts "Total: #{total_events} event(s), #{total_minutes} min"
    end
    puts "========================"
  end
end
