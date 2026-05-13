# frozen_string_literal: true

# Decorator for Charter model.
class CharterDecorator < ApplicationDecorator
  def completed_count
    @completed_count ||= completed_goals_count
  end

  def total_count
    @total_count ||= total_goals_count
  end

  def progress_percentage
    total_count.positive? ? (completed_count * 100.0 / total_count).round : 0
  end

  def progress_available?
    total_count.positive?
  end

  def progress_text
    "#{completed_count}/#{total_count} goals completed"
  end

  def progress_empty_text
    'No goals added yet.'
  end

  def progress_bar_style
    "width: #{progress_percentage}%"
  end

  def reset_in_progress?
    reset? && !completed?
  end

  def goals_completed_badge_text
    "#{completed_count}/#{total_count} completed"
  end

  def completed_date
    completed_at.strftime('%B %d, %Y')
  end

  def created_date
    created_at.strftime('%b %d, %Y')
  end

  def charter_type_label
    reset? ? 'Reset' : 'Standard'
  end

  def owner_display_name
    user&.name || user&.email || 'Unknown'
  end
end
