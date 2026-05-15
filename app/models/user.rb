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
#  tutorial_completed_at  :datetime
<<<<<<< HEAD
#  tutorial_seen          :boolean          default(FALSE), not null
=======
>>>>>>> 212949cf54f1124c960b668e623c42525f681332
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

class User < ApplicationRecord # rubocop:disable Metrics/ClassLength
  include UserProgress

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :trackable, :lockable

  serialize :reminder_days, coder: JSON
  serialize :charter_reminder_days, coder: JSON

  belongs_to :ahoy_visit,
             class_name: 'Ahoy::Visit',
             optional: true

  has_many :ahoy_events,
           class_name: 'Ahoy::Event',
           dependent: :nullify

  has_many :owned_groups, class_name: 'Core::Group', foreign_key: 'owner_id', inverse_of: :owner, dependent: :destroy
  has_one :solo_charter, -> { where(solo: true, reset: false) },
          class_name: 'Charter',
          foreign_key: 'user_id',
          dependent: :destroy,
          inverse_of: :user
  has_many :reset_charters, -> { where(solo: true, reset: true).order(created_at: :desc) },
           class_name: 'Charter',
           foreign_key: 'user_id',
           dependent: :destroy,
           inverse_of: :user
  has_many :group_memberships, class_name: 'Core::GroupMembership', dependent: :destroy
  has_many :joined_groups, through: :group_memberships, source: :group

  has_many :reviews, class_name: 'Content::Review', dependent: :destroy
  has_many :check_ins, dependent: :destroy
  has_one :user_subscriptions, dependent: :destroy
  after_create :create_default_subscription

  enum :role, { customer: 0, manager: 1, admin: 2 }

  scope :active_customers, lambda {
    customer
      .joins(:check_ins)
      .where(check_ins: { created_at: 24.hours.ago.. })
      .distinct
  }

  scope :inactive_for_reset, lambda {
    where(reset_flag: false)
      .where(banned: [nil, false])
      .where('COALESCE(current_sign_in_at, last_sign_in_at, created_at) <= ?', 7.days.ago)
  }

  scope :due_for_weekly_reset_reminder, lambda {
    where(reset_flag: true)
      .where(banned: [nil, false])
      .where(reset_reminder_sent_at: ..7.days.ago)
  }

  scope :reactivable_after_reset, lambda {
    where(reset_flag: true)
      .where(banned: [nil, false])
      .where(current_sign_in_at: 7.days.ago..)
  }

  validates :reminder_time, presence: true, if: -> { reminder_days.present? }
  validates :charter_reminder_time, presence: true, if: -> { charter_reminder_days.present? }

  def reminder_status
    if reminder_days.present?
      "On (at #{reminder_time.strftime('%H:%M')})"
    else
      'Off'
    end
  end

  def charter_reminder_status
    if charter_reminder_days.present?
      "On (at #{charter_reminder_time.strftime('%H:%M')})"
    else
      'Off'
    end
  end

  def privileged?
    manager? || admin?
  end

  def has_solo_charter? # rubocop:disable Naming/PredicatePrefix
    solo_charter.present?
  end

  def active_charter
    reset_charters.incomplete.first || solo_charter
  end

  def completed_reset_charters
    reset_charters.completed.order(completed_at: :desc)
  end

  def completed_resets?
    completed_reset_charters.exists?
  end

  def reset_popup_visible?
    reset_flag == true
  end

  def tutorial_popup_visible?
    customer? && !tutorial_seen?
  end

  def all_groups
    (owned_groups.to_a + joined_groups.to_a).uniq
  end

  def all_charters
    ([active_charter] + all_groups.map(&:charter)).compact
  end

  def tutorial_completed?
    tutorial_completed_at.present?
  end

  def mark_tutorial_completed!
    update!(tutorial_completed_at: Time.current)
  end

  def create_default_subscription
    create_user_subscriptions(
      plan_name: 0,
      active: true
    )
  end

  def purge_expired_check_ins
    days_to_keep = UserSubscriptions::MAX_RETENTION_DAYS
    check_ins.where(created_at: ..days_to_keep.days.ago).destroy_all
  end

  def visible_check_ins
    retention = user_subscriptions&.retention_days || 7
    check_ins.where(created_at: retention.days.ago..)
  end

  def active_for_authentication?
    super && !banned?
  end

  def inactive_message
    banned? ? :banned : super
  end
end
