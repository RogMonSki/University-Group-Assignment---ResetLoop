# frozen_string_literal: true

# Destroys a check-in that was flagged for deletion by an administrator.
# The caller should schedule this job to run after a grace period (e.g. 24 hours).
# The job is idempotent: if the check-in was unflagged or the grace period
# has not yet expired, it exits without action.
class PurgeFlaggedCheckInsJob < ApplicationJob
  queue_as :default

  GRACE_PERIOD = 24.hours

  def perform(check_in_id)
    check_in = CheckIn.find_by(id: check_in_id)
    return unless check_in&.flagged_for_deletion
    return if check_in.updated_at > GRACE_PERIOD.ago

    check_in.destroy
  end
end
