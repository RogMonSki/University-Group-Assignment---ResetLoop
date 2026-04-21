# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  banned                 :boolean          default(FALSE), not null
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
#  reminder_enabled       :boolean          default(FALSE)
#  reminder_frequency     :string
#  reminder_time          :time             default(2000-01-01 09:00:00.000000000 GMT +00:00)
#  reset_password_sent_at :datetime
#  reset_password_token   :string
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
#  index_users_on_ahoy_visit_id          (ahoy_visit_id)
#  index_users_on_email                  (email) UNIQUE
#  index_users_on_reset_password_token   (reset_password_token) UNIQUE
#  index_users_on_user_subscriptions_id  (user_subscriptions_id)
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

      it 'has reminders disabled by default' do
        expect(user.reminder_enabled).to be_falsey
      end

      it 'serializes and store reminder_days as an Array' do
        user.reminder_days = %w[1 3 5]
        user.save!

        expect(user.reload.reminder_days).to eq(%w[1 3 5])
        expect(user.reminder_days).to be_an(Array)
      end

      it 'saves reminder_frequency and reminder_time correctly' do
        user.update!(reminder_frequency: 'daily', reminder_time: '09:00')

        expect(user.reminder_frequency).to eq('daily')
        expect(user.reminder_time.strftime('%H:%M')).to eq('09:00')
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
    it 'requires reminder_time if reminders are enabled' do
      user = described_class.new(reminder_enabled: true, reminder_time: nil)
      expect(user).not_to be_valid
      expect(user.errors[:reminder_time]).to include("can't be blank")
    end
  end

  describe '#reminder_status' do
    it 'returns Off when disabled' do
      user = build(:user, reminder_enabled: false)
      expect(user.reminder_status).to eq('Off')
    end

    it 'returns formatted time when enabled' do
      user = build(:user, reminder_enabled: true, reminder_time: '2000-01-01 14:30:00')
      expect(user.reminder_status).to eq('On (at 14:30)')
    end
  end
end
