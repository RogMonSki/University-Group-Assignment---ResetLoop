# frozen_string_literal: true

# Provides progress tracking methods for the User model, including
# check-in streaks, weekly stats, and goal completion rates.
module UserProgress
  extend ActiveSupport::Concern

  def checked_in_today?
    check_ins.exists?(created_at: Time.current.beginning_of_day..)
  end

  def current_streak
    dates = check_in_dates
    return 0 if dates.empty? || dates.last != Time.current.to_date

    count_consecutive_days_backward(dates)
  end

  def longest_streak
    dates = check_ins.order(:created_at).pluck(:created_at).map(&:to_date).uniq
    return 0 if dates.empty?

    max = streak = 1
    dates.each_cons(2) do |a, b|
      streak = (b - a).to_i == 1 ? streak + 1 : 1
      max = streak if streak > max
    end
    max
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
    total = charters.sum(&:total_goals_count)
    return 0 if total.zero?

    completed = charters.sum(&:completed_goals_count)
    ((completed.to_f / total) * 100).round
  end

  private

  def check_in_dates
    check_ins.order(:created_at).pluck(:created_at).map(&:to_date).uniq.sort
  end

  def count_consecutive_days_backward(dates)
    streak = 1
    expected = Time.current.to_date - 1.day
    dates.reverse.each do |d|
      break if d < expected
      next if d > expected

      streak += 1
      expected -= 1.day
    end
    streak
  end

  def latest_check_in
    check_ins.order(created_at: :desc).first
  end
end
