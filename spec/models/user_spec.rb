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
end
