# handler.rb
#
# Handler is the abstraction EventRouter depends on (Dependency
# Inversion). It defines exactly one method (Interface Segregation),
# which means every subclass is fully interchangeable in the
# router's list (Liskov Substitution).
#
# Subclasses MUST override #handle. If one forgets, calling it raises
# NotImplementedError instead of silently doing nothing — that's the
# difference between a contract that's enforced and one that's just
# a comment. Delete the `raise` line and a broken handler would fail
# silently at runtime with no signal anything is wrong.

class Handler
  def handle(event)
    raise NotImplementedError, "#{self.class} must implement #handle(event)"
  end
end
