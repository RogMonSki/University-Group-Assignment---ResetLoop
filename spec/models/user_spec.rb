# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  banned                 :boolean
#  charter_reminder_days  :text
#  charter_reminder_time  :time             default(2000-01-01 09:00:00.000000000 GMT +00:00)
#  current_sign_in_at     :datetime
#  current_sign_in_ip     :string
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  failed_attempts        :integer          default(0), not null
#  last_sign_in_at        :datetime
#  last_sign_in_ip        :string
#  locked_at              :datetime
#  name                   :string
#  remember_created_at    :datetime
#  reminder_days          :text
#  reminder_time          :time             default(2000-01-01 09:00:00.000000000 GMT +00:00)
#  reset_flag             :boolean          default(FALSE)
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  reset_reminder_sent_at :datetime
#  role                   :integer          default("customer"), not null
#  sign_in_count          :integer          default(0), not null
#  unlock_token           :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  ahoy_visit_id          :bigint
#  user_subscriptions_id  :bigint
#
# Indexes
#
#  index_users_on_ahoy_visit_id           (ahoy_visit_id)
#  index_users_on_email                   (email) UNIQUE
#  index_users_on_reset_flag_and_sent_at  (reset_flag,reset_reminder_sent_at)
#  index_users_on_reset_flag_true         (reset_flag) WHERE (reset_flag = true)
#  index_users_on_reset_password_token    (reset_password_token) UNIQUE
#  index_users_on_user_subscriptions_id   (user_subscriptions_id)
#
# Foreign Keys
#
#  fk_rails_...  (ahoy_visit_id => ahoy_visits.id)
#  fk_rails_...  (user_subscriptions_id => user_subscriptions.id)
#
require 'rails_helper'

RSpec.describe User do
  describe 'Devise configuration' do
    describe 'password requirements' do
      it 'requires a minimum password length of 12 characters' do
        user = build(:user, password: 'short12345', password_confirmation: 'short12345')
        expect(user).not_to be_valid
        expect(user.errors[:password]).to be_present
      end

      it 'accepts passwords with exactly 12 characters' do
        user = build(:user, password: '123456789012', password_confirmation: '123456789012')
        expect(user).to be_valid
      end

      it 'accepts passwords with more than 12 characters' do
        user = build(:user, password: 'securepassword123', password_confirmation: 'securepassword123')
        expect(user).to be_valid
      end

      it 'rejects passwords longer than 72 characters' do
        long_password = 'a' * 73
        user = build(:user, password: long_password, password_confirmation: long_password)
        expect(user).not_to be_valid
        expect(user.errors[:password]).to be_present
      end

      it 'accepts passwords with exactly 72 characters' do
        password_72_chars = 'a' * 72
        user = build(:user, password: password_72_chars, password_confirmation: password_72_chars)
        expect(user).to be_valid
      end
    end

    describe 'lockable module' do
      let(:user) { create(:user) }

      it 'has lockable enabled' do
        expect(described_class.devise_modules).to include(:lockable)
      end

      it 'starts with zero failed attempts' do
        expect(user.failed_attempts).to eq(0)
      end

      it 'tracks failed authentication attempts' do
        user.valid_for_authentication? { false }
        expect(user.reload.failed_attempts).to eq(1)
      end

      it 'locks the account after 10 failed attempts' do
        # Directly set failed attempts and lock to avoid triggering mailer
        user.update_column(:failed_attempts, 10)
        user.lock_access!(send_instructions: false)
        expect(user.reload.access_locked?).to be true
      end

      it 'does not lock the account after 9 failed attempts' do
        9.times { user.valid_for_authentication? { false } }
        expect(user.reload.access_locked?).to be false
      end

      it 'can be unlocked' do
        # Lock the account directly without mailer
        user.lock_access!(send_instructions: false)
        expect(user.access_locked?).to be true

        user.unlock_access!
        expect(user.reload.access_locked?).to be false
      end

      it 'resets failed attempts after unlock' do
        user.update_column(:failed_attempts, 5)
        user.lock_access!(send_instructions: false)
        user.unlock_access!
        expect(user.reload.failed_attempts).to eq(0)
      end

      it 'is configured to lock after 10 attempts' do
        expect(Devise.maximum_attempts).to eq(10)
      end

      it 'is configured to unlock after 1 hour' do
        expect(Devise.unlock_in).to eq(1.hour)
      end

      it 'is configured to unlock via both email and time' do
        expect(Devise.unlock_strategy).to eq(:both)
      end
    end

    describe 'Reminder settings' do
      let(:user) { create(:user) }

      it 'serializes and stores reminder_days as an Array' do
        user.reminder_days = %w[Monday Wednesday Friday]
        user.save!

        expect(user.reload.reminder_days).to eq(%w[Monday Wednesday Friday])
        expect(user.reminder_days).to be_an(Array)
      end

      it 'serializes and stores charter_reminder_days as an Array' do
        user.charter_reminder_days = %w[Monday Wednesday Friday]
        user.save!

        expect(user.reload.charter_reminder_days).to eq(%w[Monday Wednesday Friday])
        expect(user.charter_reminder_days).to be_an(Array)
      end

      it 'saves reminder_time correctly' do
        user.update!(reminder_time: '09:00')
        expect(user.reminder_time.strftime('%H:%M')).to eq('09:00')
      end

      it 'saves charter_reminder_time correctly' do
        user.update!(charter_reminder_time: '10:00')
        expect(user.charter_reminder_time.strftime('%H:%M')).to eq('10:00')
      end
    end

    describe 'paranoid mode' do
      it 'has paranoid mode enabled' do
        expect(Devise.paranoid).to be true
      end
    end

    describe 'devise modules' do
      it 'includes all expected security modules' do
        expected_modules = %i[database_authenticatable registerable recoverable
                              rememberable validatable trackable lockable]
        expected_modules.each do |mod|
          expect(described_class.devise_modules).to include(mod)
        end
      end
    end
  end

  describe '.active_customers' do
    let(:customer) { create(:user, :customer) }
    let(:manager) { create(:user, :manager) }
    let(:admin) { create(:user, :admin) }

    it 'returns customers with a check-in in the last 24 hours' do
      create(:check_in, user: customer, created_at: 1.hour.ago)
      expect(described_class.active_customers).to include(customer)
    end

    it 'excludes customers with no check-ins' do
      expect(described_class.active_customers).not_to include(customer)
    end

    it 'excludes customers whose last check-in was more than 24 hours ago' do
      create(:check_in, user: customer, created_at: 25.hours.ago)
      expect(described_class.active_customers).not_to include(customer)
    end

    it 'excludes managers even if they have a recent check-in' do
      create(:check_in, user: manager, created_at: 1.hour.ago)
      expect(described_class.active_customers).not_to include(manager)
    end

    it 'excludes admins even if they have a recent check-in' do
      create(:check_in, user: admin, created_at: 1.hour.ago)
      expect(described_class.active_customers).not_to include(admin)
    end

    it 'does not return duplicates for users with multiple recent check-ins' do
      create(:check_in, user: customer, created_at: 1.hour.ago)
      create(:check_in, user: customer, created_at: 2.hours.ago)
      expect(described_class.active_customers.where(id: customer.id).count).to eq(1)
    end
  end

  describe 'ban functionality' do
    describe '#active_for_authentication?' do
      it 'returns true for a non-banned user' do
        user = create(:user)
        expect(user.active_for_authentication?).to be true
      end

      it 'returns false for a banned user' do
        user = create(:user, :banned)
        expect(user.active_for_authentication?).to be false
      end
    end

    describe '#inactive_message' do
      it 'returns :banned for a banned user' do
        user = create(:user, :banned)
        expect(user.inactive_message).to eq(:banned)
      end

      it 'does not return :banned for a non-banned user' do
        user = create(:user)
        expect(user.inactive_message).not_to eq(:banned)
      end
    end
  end

  describe 'reminder validations' do
    it 'requires reminder_time if reminder_days are present' do
      user = build(:user, reminder_days: ['Monday'], reminder_time: nil)
      expect(user).not_to be_valid
      expect(user.errors[:reminder_time]).to include("can't be blank")
    end

    it 'does not require reminder_time if reminder_days are blank' do
      user = build(:user, reminder_days: [], reminder_time: nil)
      expect(user).to be_valid
    end

    it 'requires charter_reminder_time if charter_reminder_days are present' do
      user = build(:user, charter_reminder_days: ['Monday'], charter_reminder_time: nil)
      expect(user).not_to be_valid
      expect(user.errors[:charter_reminder_time]).to include("can't be blank")
    end

    it 'does not require charter_reminder_time if charter_reminder_days are blank' do
      user = build(:user, charter_reminder_days: [], charter_reminder_time: nil)
      expect(user).to be_valid
    end
  end

  describe '#reminder_status' do
    it 'returns Off when reminder_days are blank' do
      user = build(:user, reminder_days: [])
      expect(user.reminder_status).to eq('Off')
    end

    it 'returns formatted time when reminder_days are present' do
      user = build(:user, reminder_days: %w[Monday Wednesday], reminder_time: '2000-01-01 14:30:00')
      expect(user.reminder_status).to eq('On (at 14:30)')
    end
  end

  describe '#charter_reminder_status' do
    it 'returns Off when charter_reminder_days are blank' do
      user = build(:user, charter_reminder_days: [])
      expect(user.charter_reminder_status).to eq('Off')
    end

    it 'returns formatted time when charter_reminder_days are present' do
      user = build(:user, charter_reminder_days: %w[Tuesday Thursday], charter_reminder_time: '2000-01-01 10:00:00')
      expect(user.charter_reminder_status).to eq('On (at 10:00)')
    end
  end

  describe '#purge_expired_check_ins' do
    let(:user) { create(:user, :customer) }

    it 'does not destroy check-ins within 365 days for a free user' do
      old_check_in = create(:check_in, user: user, created_at: 8.days.ago)
      expect { user.purge_expired_check_ins }.not_to change(CheckIn, :count)
      expect(CheckIn.exists?(old_check_in.id)).to be true
    end

    it 'does not destroy check-ins within 365 days for a professional user' do
      user.user_subscriptions.update!(plan_name: :professional)
      old_check_in = create(:check_in, user: user, created_at: 91.days.ago)
      expect { user.purge_expired_check_ins }.not_to change(CheckIn, :count)
      expect(CheckIn.exists?(old_check_in.id)).to be true
    end

    it 'destroys check-ins older than 365 days' do
      expired = create(:check_in, user: user, created_at: 366.days.ago)
      expect { user.purge_expired_check_ins }.to change(CheckIn, :count).by(-1)
      expect(CheckIn.exists?(expired.id)).to be false
    end

    it 'does not destroy other users check-ins' do
      other_user = create(:user, :customer)
      other_check_in = create(:check_in, user: other_user, created_at: 366.days.ago)
      expect { user.purge_expired_check_ins }.not_to change(CheckIn, :count)
      expect(CheckIn.exists?(other_check_in.id)).to be true
    end
  end

  describe '#visible_check_ins' do
    let(:user) { create(:user, :customer) }

    it 'returns check-ins within the free plan retention window' do
      fresh = create(:check_in, user: user, created_at: 6.days.ago)
      create(:check_in, user: user, created_at: 8.days.ago)
      expect(user.visible_check_ins).to include(fresh)
    end

    it 'excludes check-ins outside the free plan retention window' do
      create(:check_in, user: user, created_at: 6.days.ago)
      old = create(:check_in, user: user, created_at: 8.days.ago)
      expect(user.visible_check_ins).not_to include(old)
    end

    it 'adjusts visibility when the plan is upgraded' do
      create(:check_in, user: user, created_at: 8.days.ago)
      expect(user.visible_check_ins.count).to eq(0)

      user.user_subscriptions.update!(plan_name: :professional)
      expect(user.visible_check_ins.count).to eq(1)
    end

    it 'defaults to 7 days when no subscription exists' do
      user_without_subscription = create(:user, :customer)
      user_without_subscription.user_subscriptions.destroy
      fresh = create(:check_in, user: user_without_subscription, created_at: 6.days.ago)
      old = create(:check_in, user: user_without_subscription, created_at: 8.days.ago)
      expect(user_without_subscription.visible_check_ins).to include(fresh)
      expect(user_without_subscription.visible_check_ins).not_to include(old)
    end
  end

  describe '#checked_in_today?' do
    let(:user) { create(:user, :customer) }

    it 'returns true when user has a check-in today' do
      create(:check_in, user: user, created_at: Time.current)
      expect(user.checked_in_today?).to be true
    end

    it 'returns false when user has no check-in today' do
      create(:check_in, user: user, created_at: 1.day.ago)
      expect(user.checked_in_today?).to be false
    end

    it 'returns false when user has no check-ins at all' do
      expect(user.checked_in_today?).to be false
    end
  end

  describe '#current_streak' do
    let(:user) { create(:user, :customer) }

    it 'returns 0 when user has no check-ins' do
      expect(user.current_streak).to eq(0)
    end

    it 'returns 1 when user checked in today' do
      create(:check_in, user: user, created_at: Time.current)
      expect(user.current_streak).to eq(1)
    end

    it 'returns 0 when last check-in was yesterday with no check-in today' do
      create(:check_in, user: user, created_at: 1.day.ago)
      expect(user.current_streak).to eq(0)
    end

    it 'returns streak count for consecutive days including today' do
      create(:check_in, user: user, created_at: Time.current)
      create(:check_in, user: user, created_at: 1.day.ago)
      create(:check_in, user: user, created_at: 2.days.ago)
      expect(user.current_streak).to eq(3)
    end

    it 'breaks streak when a day is missing' do
      create(:check_in, user: user, created_at: Time.current)
      create(:check_in, user: user, created_at: 2.days.ago)
      expect(user.current_streak).to eq(1)
    end

    it 'returns 0 when last check-in is older than yesterday' do
      create(:check_in, user: user, created_at: 2.days.ago)
      expect(user.current_streak).to eq(0)
    end
  end

  describe '#longest_streak' do
    let(:user) { create(:user, :customer) }

    it 'returns 0 when user has no check-ins' do
      expect(user.longest_streak).to eq(0)
    end

    it 'returns 1 for a single check-in' do
      create(:check_in, user: user, created_at: Time.current)
      expect(user.longest_streak).to eq(1)
    end

    it 'returns the longest consecutive run' do
      create(:check_in, user: user, created_at: 5.days.ago)
      create(:check_in, user: user, created_at: 4.days.ago)
      create(:check_in, user: user, created_at: 3.days.ago)
      create(:check_in, user: user, created_at: 1.day.ago)
      create(:check_in, user: user, created_at: Time.current)
      expect(user.longest_streak).to eq(3)
    end

    it 'handles multiple check-ins on the same day' do
      create(:check_in, user: user, created_at: Time.current)
      create(:check_in, user: user, created_at: 1.hour.ago)
      expect(user.longest_streak).to eq(1)
    end
  end

  describe '#check_ins_this_week' do
    let(:user) { create(:user, :customer) }

    it 'returns count of check-ins this week' do
      create(:check_in, user: user, created_at: Time.current)
      create(:check_in, user: user, created_at: 2.days.ago)
      expect(user.check_ins_this_week).to eq(2)
    end

    it 'excludes check-ins from last week' do
      create(:check_in, user: user, created_at: 2.weeks.ago)
      expect(user.check_ins_this_week).to eq(0)
    end
  end

  describe '#goals_completed_this_week' do
    let(:user) { create(:user, :customer) }
    let(:charter) { create(:charter, :solo, user: user) }

    it 'returns count of goals completed this week' do
      create(:goal, owner: charter, status: true, completed_at: 1.day.ago)
      create(:goal, owner: charter, status: true, completed_at: 2.days.ago)
      expect(user.goals_completed_this_week).to eq(2)
    end

    it 'excludes goals completed last week' do
      create(:goal, owner: charter, status: true, completed_at: 2.weeks.ago)
      expect(user.goals_completed_this_week).to eq(0)
    end

    it 'excludes incomplete goals' do
      create(:goal, owner: charter, status: false)
      expect(user.goals_completed_this_week).to eq(0)
    end
  end

  describe '#overall_completion_rate' do
    let(:user) { create(:user, :customer) }

    it 'returns 0 when user has no charters' do
      expect(user.overall_completion_rate).to eq(0)
    end

    it 'returns 0 when user has no goals' do
      create(:charter, :solo, user: user)
      expect(user.overall_completion_rate).to eq(0)
    end

    it 'returns rounded percentage of completed goals' do
      charter = create(:charter, :solo, user: user)
      create(:goal, owner: charter, status: true)
      create(:goal, owner: charter, status: false)
      create(:goal, owner: charter, status: false)
      expect(user.overall_completion_rate).to eq(33)
    end

    it 'returns 100 when all goals are complete' do
      charter = create(:charter, :solo, user: user)
      create(:goal, owner: charter, status: true)
      create(:goal, owner: charter, status: true)
      expect(user.overall_completion_rate).to eq(100)
    end

    describe '.inactive_for_reset' do
      let!(:inactive_user) { create(:user, :inactive_for_reset) }
      let!(:active_user) do
        create(:user, last_sign_in_at: 1.day.ago, current_sign_in_at: 1.day.ago, reset_flag: false)
      end
      let!(:never_signed_in_old) do
        create(:user, last_sign_in_at: nil, current_sign_in_at: nil, created_at: 8.days.ago, reset_flag: false)
      end
      let!(:banned_inactive_user) do
        create(:user, :banned, last_sign_in_at: 8.days.ago, current_sign_in_at: 8.days.ago, reset_flag: false)
      end
      let!(:already_flagged_user) do
        create(:user, reset_flag: true, last_sign_in_at: 8.days.ago, current_sign_in_at: 8.days.ago)
      end

      it 'returns users whose most recent sign-in is 7+ days ago' do
        expect(described_class.inactive_for_reset).to include(inactive_user)
      end

      it 'returns users who never signed in but were created 7+ days ago' do
        expect(described_class.inactive_for_reset).to include(never_signed_in_old)
      end

      it 'excludes users who signed in within 7 days' do
        expect(described_class.inactive_for_reset).not_to include(active_user)
      end

      it 'excludes users who never signed in and were created within 7 days' do
        never_signed_in_new = create(:user, last_sign_in_at: nil, current_sign_in_at: nil,
                                            created_at: 1.day.ago, reset_flag: false)
        expect(described_class.inactive_for_reset).not_to include(never_signed_in_new)
      end

      it 'excludes banned users' do
        expect(described_class.inactive_for_reset).not_to include(banned_inactive_user)
      end

      it 'excludes users already flagged' do
        expect(described_class.inactive_for_reset).not_to include(already_flagged_user)
      end
    end

    describe '.due_for_weekly_reset_reminder' do
      let!(:flagged_user_due) { create(:user, :reset_flagged) }
      let!(:flagged_user_not_due) do
        create(:user, reset_flag: true, reset_reminder_sent_at: 1.day.ago,
                      last_sign_in_at: 10.days.ago, current_sign_in_at: 10.days.ago)
      end
      let!(:banned_flagged_user) do
        create(:user, :banned, reset_flag: true, reset_reminder_sent_at: 8.days.ago)
      end
      let!(:unflagged_user) { create(:user, reset_flag: false) }

      it 'returns flagged users whose reset_reminder_sent_at is 7+ days ago' do
        expect(described_class.due_for_weekly_reset_reminder).to include(flagged_user_due)
      end

      it 'excludes flagged users whose reset_reminder_sent_at is within 7 days' do
        expect(described_class.due_for_weekly_reset_reminder).not_to include(flagged_user_not_due)
      end

      it 'excludes banned flagged users' do
        expect(described_class.due_for_weekly_reset_reminder).not_to include(banned_flagged_user)
      end

      it 'excludes unflagged users' do
        expect(described_class.due_for_weekly_reset_reminder).not_to include(unflagged_user)
      end
    end

    describe '.reactivable_after_reset' do
      let!(:returning_user) do
        create(:user, reset_flag: true, current_sign_in_at: 1.day.ago,
                      last_sign_in_at: 10.days.ago)
      end
      let!(:still_inactive_user) do
        create(:user, reset_flag: true, current_sign_in_at: 10.days.ago,
                      last_sign_in_at: 10.days.ago)
      end
      let!(:unflagged_user) do
        create(:user, reset_flag: false, current_sign_in_at: 1.day.ago)
      end

      it 'returns flagged users with current_sign_in_at within 7 days' do
        expect(described_class.reactivable_after_reset).to include(returning_user)
      end

      it 'excludes flagged users whose current_sign_in_at is older than 7 days' do
        expect(described_class.reactivable_after_reset).not_to include(still_inactive_user)
      end

      it 'excludes unflagged users' do
        expect(described_class.reactivable_after_reset).not_to include(unflagged_user)
      end
    end

    describe '#active_charter' do
      let(:user_with_original) { create(:user) }
      let(:user_with_reset) { create(:user) }
      let(:user_without_charter) { create(:user) }

      before do
        create(:charter, :solo, user: user_with_original)
        create(:charter, :solo, user: user_with_reset)
        create(:charter, :solo, :reset, user: user_with_reset)
      end

      it 'returns the original solo charter when no reset charter exists' do
        expect(user_with_original.active_charter).to eq(user_with_original.solo_charter)
        expect(user_with_original.active_charter.reset?).to be false
      end

      it 'returns the reset charter when one exists' do
        expect(user_with_reset.active_charter).to eq(user_with_reset.reset_charters.first)
        expect(user_with_reset.active_charter.reset?).to be true
      end

      it 'returns nil when the user has no charter' do
        expect(user_without_charter.active_charter).to be_nil
      end

      it 'returns solo_charter when reset charter is completed' do
        user = create(:user)
        solo = create(:charter, :solo, user: user)
        create(:charter, :solo, :reset, user: user, completed_at: Time.current)
        expect(user.active_charter).to eq(solo)
      end

      it 'returns solo_charter when reset charter is completed but another incomplete reset exists' do
        user = create(:user)
        create(:charter, :solo, user: user)
        create(:charter, :solo, :reset, user: user, completed_at: 2.days.ago)
        incomplete_reset = create(:charter, :solo, :reset, user: user)
        expect(user.active_charter).to eq(incomplete_reset)
      end
    end

    describe '#reset_popup_visible?' do
      it 'returns true when reset_flag is true' do
        user = build(:user, reset_flag: true)
        expect(user.reset_popup_visible?).to be true
      end

      it 'returns false when reset_flag is false' do
        user = build(:user, reset_flag: false)
        expect(user.reset_popup_visible?).to be false
      end
    end

    describe '#completed_reset_charters' do
      it 'returns only completed reset charters' do
        user = create(:user)
        create(:charter, :solo, user: user)
        complete = create(:charter, :solo, :reset, user: user, completed_at: Time.current)
        incomplete = create(:charter, :solo, :reset, user: user)
        expect(user.completed_reset_charters).to include(complete)
        expect(user.completed_reset_charters).not_to include(incomplete)
      end

      it 'orders by completed_at descending' do
        user = create(:user)
        older = create(:charter, :solo, :reset, user: user, completed_at: 2.days.ago)
        newer = create(:charter, :solo, :reset, user: user, completed_at: Time.current)
        expect(user.completed_reset_charters.first).to eq(newer)
        expect(user.completed_reset_charters.last).to eq(older)
      end
    end

    describe '#completed_resets?' do
      it 'returns true when user has completed reset charters' do
        user = create(:user)
        create(:charter, :solo, user: user)
        create(:charter, :solo, :reset, user: user, completed_at: Time.current)
        expect(user.completed_resets?).to be true
      end

      it 'returns false when user has no completed reset charters' do
        user = create(:user)
        create(:charter, :solo, user: user)
        expect(user.completed_resets?).to be false
      end

      it 'returns false when user has only incomplete reset charters' do
        user = create(:user)
        create(:charter, :solo, user: user)
        create(:charter, :solo, :reset, user: user)
        expect(user.completed_resets?).to be false
      end
    end

    describe 'charter destruction on user destroy' do
      let(:user) { create(:user) }

      before do
        create(:charter, :solo, user: user)
        create(:charter, :solo, :reset, user: user)
      end

      it 'destroys all solo charters when the user is destroyed' do
        expect { user.destroy }.to change(Charter, :count).by(-2)
      end
    end
  end
end
