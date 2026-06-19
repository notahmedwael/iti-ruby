# Bonus — The Architect's Test (answered before writing code)

1. **Class name and location**: `SlackHandler`, in `lib/slack_handler.rb` —
   same directory as every other output, because it's just another
   Strategy implementation of the same `Handler` interface.

2. **The one method it must implement**: `handle(event)`. Nothing else.
   That's the entire contract `Handler` defines.

3. **Every existing file I would open to plug it in**:
   - `main.rb` only — to `require_relative "lib/slack_handler"` and add
     one line: `router.register(SlackHandler.new(webhook_url))`.

4. **Does that list include the router or the shared interface?**
   No. `lib/event_router.rb` and `lib/handler.rb` are not touched.
   If they had to be, that would violate **Open/Closed** (the router
   would need editing every time a new output is added) and likely
   **Dependency Inversion** too (the router would start depending on
   a concrete class instead of the abstraction). Since neither file
   needs to change, the design holds.

Now implementing it to verify the prediction was correct.
