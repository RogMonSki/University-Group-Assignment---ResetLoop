require "rails_helper"

RSpec.describe "Reminder Jobs", type: :job do
  let!(:user_with_reminder) { create(:user, reminder_enabled: true, reminder_days: [Time.current.strftime("%A")]) }
  let!(:user_disabled) { create(:user, reminder_enabled: false) }

  describe ScheduleDailyRemindersJob do
    it "enqueues a SendUserReminderJob for enabled users" do
      ActiveJob::Base.queue_adapter = :test
      expect {
        ScheduleDailyRemindersJob.perform_now
      }.to have_enqueued_job(SendUserReminderJob).with(user_with_reminder.id)
    end

    it "does not enqueue for disabled users" do
      ActiveJob::Base.queue_adapter = :test
      expect {
        ScheduleDailyRemindersJob.perform_now
      }.not_to have_enqueued_job(SendUserReminderJob).with(user_disabled.id)
    end
  end

  describe SendUserReminderJob do
    it "sends an email if the user has NOT checked in today" do
      expect {
        SendUserReminderJob.perform_now(user_with_reminder.id)
      }.to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it "does NOT send an email if the user HAS already checked in today" do
      create(:check_in, user: user_with_reminder)
      
      expect {
        SendUserReminderJob.perform_now(user_with_reminder.id)
      }.not_to change { ActionMailer::Base.deliveries.count }
    end
  end
end
