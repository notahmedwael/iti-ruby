# slack_handler.rb
#
# Bonus output. Posts a message to a Slack Incoming Webhook URL
# every time an event is dispatched. Like every other handler, it
# does exactly one thing and has zero knowledge that ConsoleHandler,
# FileHandler, SqliteHandler, or StatsHandler exist.
#
# Confirms the written prediction in ARCHITECTS_TEST_ANSWERS.md:
# adding this required creating this one file and editing main.rb
# only. lib/event_router.rb and lib/handler.rb were not touched.

require_relative "handler"
require "net/http"
require "uri"
require "json"

class SlackHandler < Handler
  def initialize(webhook_url)
    @uri = URI.parse(webhook_url)
  end

  def handle(event)
    payload = { text: event.to_line }
    request = Net::HTTP::Post.new(@uri.path)
    request.content_type = "application/json"
    request.body = JSON.dump(payload)

    Net::HTTP.start(@uri.host, @uri.port, use_ssl: @uri.scheme == "https") do |http|
      http.request(request)
    end
  rescue StandardError => e
    # A failed Slack post should never crash event logging for the
    # other handlers — fail loudly to stderr instead, but don't blow
    # up the whole dispatch loop.
    warn "SlackHandler failed to post: #{e.message}"
  end
end
