# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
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
#
# Indexes
#
#  index_users_on_ahoy_visit_id         (ahoy_visit_id)
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (ahoy_visit_id => ahoy_visits.id)
#
class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :trackable, :lockable

  serialize :reminder_days, coder: JSON

  belongs_to :ahoy_visit,
             class_name: 'Ahoy::Visit',
             optional: true

  has_many :ahoy_events,
           class_name: 'Ahoy::Event',
           dependent: :nullify

  has_many :reviews, dependent: :destroy
  has_many :check_ins, dependent: :destroy
  enum :role, { customer: 0, manager: 1, admin: 2 }

  validates :reminder_time, presence: true, if: :reminder_enabled?

  def reminder_status
    reminder_enabled ? "On (at #{reminder_time.strftime('%H:%M')})" : 'Off'
  end

  def privileged?
    manager? || admin?
  end
end
