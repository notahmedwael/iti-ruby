# file_handler.rb
#
# Does exactly one thing: append the event line to a log file.
# Opens and closes the file on every call so it stays correct even
# if the process is killed mid-run; no shared file handle state to
# manage, no knowledge of the console or the database.

require_relative "handler"

class FileHandler < Handler
  def initialize(path = "lifetrack.log")
    @path = path
  end

  def handle(event)
    File.open(@path, "a") { |f| f.puts(event.to_line) }
  end
end
