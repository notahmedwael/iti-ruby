# event_router.rb
#
# EventRouter is the Observer "subject". It keeps a list of Handler
# objects and notifies every one of them when an event fires. It
# never names a concrete handler class anywhere in this file — it
# only ever calls the abstract `handle` method (Dependency Inversion).
#
# This is what makes Open/Closed possible: adding a new output means
# creating a new Handler subclass and registering an instance of it
# at the entry point. This file never has to change.

require_relative "handler"

class EventRouter
  def initialize
    @handlers = []
  end

  # Accepts any object responding to #handle — duck-typed against
  # the Handler contract rather than checked with is_a?, but in
  # practice every registered handler subclasses Handler so the
  # NotImplementedError safety net still applies.
  def register(handler)
    @handlers << handler
    self
  end

  # Fan-out: every registered handler fires for every dispatched
  # event, synchronously, in registration order. None of them know
  # about each other or about how many other handlers exist.
  def dispatch(event)
    @handlers.each { |handler| handler.handle(event) }
  end

  def handlers
    @handlers.dup
  end
end
