# frozen_string_literal: true

# Decorator for Interest model presentation logic.
class InterestDecorator < ApplicationDecorator
  def display_name
    username.presence || 'No name'
  end

  def display_email
    email.presence || 'No email'
  end

  def details_preview
    h.truncate(details, length: 50)
  end

  def submitted_ago
    "#{h.time_ago_in_words(created_at)} ago"
  end

  def journey_name
    username.presence || 'Unknown User'
  end
end
