# console_handler.rb
#
# Does exactly one thing: print the event line to the terminal.
# No file I/O, no database, no knowledge that other handlers exist.

require_relative "handler"

class ConsoleHandler < Handler
  def handle(event)
    puts event.to_line
  end
end
