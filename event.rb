# event.rb
#
# Event is a pure data carrier. It knows nothing about the console,
# files, SQLite, or Slack. It deliberately has zero behavior beyond
# holding and formatting its own fields — storage/display logic lives
# in the handlers, never here. That separation is what lets every
# Handler subclass stay ignorant of the others.

class Event
  attr_reader :type, :description, :duration, :timestamp

  def initialize(type:, description:, duration:)
    @type        = type.to_s.upcase
    @description = description
    @duration    = duration.to_i
    @timestamp   = Time.now
  end

  # Single shared formatting helper so every handler that wants a
  # human-readable timestamp doesn't reinvent the format string.
  def formatted_timestamp
    timestamp.strftime("%Y-%m-%d %H:%M")
  end

  def to_line
    "[#{formatted_timestamp}] #{type} — #{description} (#{duration} min)"
  end
end
