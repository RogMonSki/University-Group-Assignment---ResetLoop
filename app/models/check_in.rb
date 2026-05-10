# frozen_string_literal: true

# == Schema Information
#
# Table name: check_ins
#
#  id                   :bigint           not null, primary key
#  caption              :text
#  check_in_type        :integer          default("text"), not null
#  flagged_for_deletion :boolean          default(FALSE), not null
#  reports_count        :integer          default(0), not null
#  title                :string           default(""), not null
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  user_id              :bigint           not null
#
# Indexes
#
#  index_check_ins_on_check_in_type  (check_in_type)
#  index_check_ins_on_created_at     (created_at)
#  index_check_ins_on_user_id        (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class CheckIn < ApplicationRecord
  MAX_TAGGED_GOALS = 3

  belongs_to :user

  has_one_attached :media
  has_many :check_in_goals, dependent: :destroy
  has_many :goals, through: :check_in_goals
  has_many :content_reports, dependent: :destroy

  enum :check_in_type, { text: 0, photo: 1, video: 2, voice: 3 }

  REPORT_THRESHOLD = 3

  scope :this_week, -> { where(created_at: Time.current.beginning_of_week..) }
  scope :this_month, -> { where(created_at: Time.current.beginning_of_month..) }
  scope :within_retention, ->(days) { where(created_at: days.days.ago..) }
  scope :visible_in_feed, -> { where(flagged_for_deletion: false, reports_count: ...REPORT_THRESHOLD) }
  scope :reported_for_review, -> { where(reports_count: REPORT_THRESHOLD.., flagged_for_deletion: false) }

  def report!(user)
    report = content_reports.create(user: user)
    return false unless report.persisted?

    increment!(:reports_count) # rubocop:disable Rails/SkipsModelValidations
    true
  rescue ActiveRecord::RecordNotUnique
    false
  end

  def self.progressive_for_user(user, limit: 5)
    charter = user.active_charter
    return none unless charter

    top_goal = goal_with_most_check_ins(charter)
    return fallback_check_ins(user, limit) unless top_goal

    check_in_ids = check_in_ids_for_goal(top_goal, user)
    evenly_spaced_ids = evenly_spaced_ids_from(check_in_ids, limit)
    where(id: evenly_spaced_ids, user_id: user.id).visible_in_feed
                                                  .order(created_at: :asc)
  end

  def self.goal_with_most_check_ins(charter)
    charter.goals
           .joins(:check_in_goals)
           .group('goals.id')
           .order('COUNT(check_in_goals.id) DESC')
           .limit(1)
           .first
  end

  def self.check_in_ids_for_goal(goal, user)
    goal.check_in_goals
        .joins(:check_in)
        .where(check_ins: { user_id: user.id, flagged_for_deletion: false, reports_count: ...REPORT_THRESHOLD })
        .order(CheckIn.arel_table[:check_in_type].eq(1).desc, CheckIn.arel_table[:created_at].asc)
        .pluck(:check_in_id)
  end

  def self.fallback_check_ins(user, limit)
    visible_in_feed.where(user_id: user.id)
                   .order(created_at: :desc)
                   .limit(limit)
  end

  def self.evenly_spaced_ids_from(ids, limit)
    return ids if ids.length <= limit

    step = (ids.length - 1).to_f / (limit - 1)
    (0...limit).map { |i| ids[(i * step).round] }
  end

  def self.for_charter(charter, user:, within: 365.days)
    joins(check_in_goals: :goal)
      .where(goals: { owner_type: 'Charter', owner_id: charter.id })
      .where(user_id: user.id, flagged_for_deletion: false)
      .where(created_at: within.ago..)
      .distinct
      .order(created_at: :desc)
  end

  validates :check_in_type, presence: true
  validates :title, presence: true
  validate :acceptable_media, if: -> { media.attached? }
  validate :goals_count_within_limit
  validate :goals_are_incomplete

  PHOTO_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze
  VIDEO_TYPES = %w[video/mp4 video/quicktime video/x-msvideo video/webm].freeze

  private

  def goals_count_within_limit
    return if goals.size <= MAX_TAGGED_GOALS

    errors.add(:goals, "cannot tag more than #{MAX_TAGGED_GOALS} goals")
  end

  def goals_are_incomplete
    return unless goals.any?(&:status)

    errors.add(:goals, 'cannot tag goals that are already complete')
  end

  def acceptable_media
    return unless media.attached?

    validate_photo if photo?
    validate_video if video?
    validate_audio if voice?
  end

  def validate_photo
    errors.add(:media, 'must be a JPG, PNG image') unless media.content_type.in?(PHOTO_TYPES)
    errors.add(:media, 'must be less than 10MB') if media.byte_size > 10.megabytes
  end

  def validate_video
    errors.add(:media, 'must be an MP4, MOV, AVI, or WebM video') unless media.content_type.in?(VIDEO_TYPES)
    errors.add(:media, 'must be less than 50MB') if media.byte_size > 50.megabytes
  end

  def validate_audio
    audio_types = %w[audio/webm audio/mp4 audio/ogg]
    errors.add(:media, 'must be a valid audio file') unless media.content_type.in?(audio_types)
    errors.add(:media, 'must be less than 50MB') if media.byte_size > 50.megabytes
  end
end
