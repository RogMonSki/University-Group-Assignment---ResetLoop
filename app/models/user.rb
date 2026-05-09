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

  serialize :reminder_days, coder: JSON
  serialize :charter_reminder_days, coder: JSON

  belongs_to :ahoy_visit,
             class_name: 'Ahoy::Visit',
             optional: true

  has_many :ahoy_events,
           class_name: 'Ahoy::Event',
           dependent: :nullify

  has_many :owned_groups, class_name: 'Core::Group', foreign_key: 'owner_id', inverse_of: :owner, dependent: :destroy
  has_one :solo_charter, -> { where(solo: true) },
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

  def all_groups
    (owned_groups.to_a + joined_groups.to_a).uniq
  end

  def all_charters
    ([solo_charter] + all_groups.map(&:charter)).compact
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

  def checked_in_today?
    check_ins.exists?(created_at: Time.current.beginning_of_day..)
  end

  def current_streak
    last_check = latest_check_in
    return 0 if last_check.nil? || last_check.created_at.to_date < (Time.current - 1.day).to_date

    streak = 0
    date = Time.current.to_date

    loop do
      break unless check_ins.exists?(created_at: date.all_day)

      streak += 1
      date -= 1.day
    end

    streak
  end

  def longest_streak
    dates = check_ins.order(:created_at).pluck(:created_at)
                     .map(&:to_date)
                     .uniq
    return 0 if dates.empty?

    max_streak = current = 1

    (1...dates.length).each do |i|
      if (dates[i] - dates[i - 1]).to_i == 1
        current += 1
        max_streak = current if current > max_streak
      else
        current = 1
      end
    end

    max_streak
  end

  def check_ins_this_week
    check_ins.this_week.count
  end

  def goals_completed_this_week
    Goal.where(owner: all_charters)
        .completed_this_week
        .count
  end

  def overall_completion_rate
    charters = all_charters
    total = charters.sum { |c| c.total_goals_count }
    return 0 if total.zero?

    completed = charters.sum { |c| c.completed_goals_count }
    ((completed.to_f / total) * 100).round
  end

  def active_for_authentication?
    super && !banned?
  end

  def inactive_message
    banned? ? :banned : super
  end

  private

  def latest_check_in
    check_ins.order(created_at: :desc).first
  end
end
