# frozen_string_literal: true

# Decorator for CheckIn model.
class CheckInDecorator < ApplicationDecorator
  FEED_ICON_CLASSES = {
    'text' => 'bi-chat-text-fill',
    'photo' => 'bi-camera-fill',
    'video' => 'bi-camera-video-fill',
    'voice' => 'bi-mic-fill'
  }.freeze

  ADMIN_TYPE_BADGE_CLASSES = {
    'text' => 'bg-secondary',
    'photo' => 'bg-primary',
    'video' => 'bg-danger',
    'voice' => 'bg-warning text-dark'
  }.freeze

  def display_type
    check_in_type.capitalize
  end

  def feed_icon_class
    "#{FEED_ICON_CLASSES.fetch(check_in_type)} fs-4 text-primary"
  end

  def admin_type_badge_class
    ADMIN_TYPE_BADGE_CLASSES.fetch(check_in_type)
  end

  def feed_timestamp
    created_at.strftime('%B %d, %Y at %I:%M %p')
  end

  def display_date
    created_at.strftime('%B %d, %Y')
  end

  def admin_time
    created_at.strftime('%H:%M')
  end

  def admin_date
    created_at.strftime('%b %d')
  end

  def title_preview
    h.truncate(title, length: 40)
  end

  def report_warning_row_class
    'table-warning' if reports_count >= CheckIn::REPORT_THRESHOLD
  end

  def flag_button_class
    flagged_for_deletion ? 'btn-outline-warning' : 'btn-outline-danger'
  end

  def flag_icon_class
    flagged_for_deletion ? 'bi bi-arrow-counterclockwise me-1' : 'bi bi-trash me-1'
  end

  def flag_label
    flagged_for_deletion ? 'Restore' : 'Delete'
  end

  def media_url
    h.url_for(media) if media.attached?
  end

  def inline_media_url
    return '' unless media.attached?

    h.rails_blob_path(media, disposition: 'inline').to_s
  end

  def attached_media_type
    media.attached? ? check_in_type.to_s : ''
  end

  def feed_json
    {
      id: id,
      check_in_type: check_in_type,
      title: title,
      caption: caption,
      created_at: feed_timestamp,
      media_url: media_url,
      goals: goals.map { |goal| { id: goal.id, title: goal.title } }
    }
  end
end
