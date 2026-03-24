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
class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :trackable, :lockable

  belongs_to :ahoy_visit,
             class_name: 'Ahoy::Visit',
             optional: true

  has_many :ahoy_events,
           class_name: 'Ahoy::Event',
           dependent: :nullify

  has_many :owned_groups, class_name: 'Group', foreign_key: 'owner_id', inverse_of: :owner, dependent: :destroy

  has_many :memberships, dependent: :destroy
  has_many :groups, through: :memberships

  has_many :reviews, dependent: :destroy
  enum :role, { customer: 0, manager: 1, admin: 2 }

  def privileged?
    manager? || admin?
  end

  def has_solo_charter? # rubocop:disable Naming/PredicatePrefix
    owned_groups.any?(&:solo_charter?)
  end

  def solo_charter
    owned_groups.find(&:solo_charter?)
  end

  def has_group_charters? # rubocop:disable Naming/PredicatePrefix
    owned_groups.any? { |g| !g.solo_charter? }
  end

  def active_for_authentication?
    super && !banned?
  end

  def inactive_message
    banned? ? :banned : super
  end
end
