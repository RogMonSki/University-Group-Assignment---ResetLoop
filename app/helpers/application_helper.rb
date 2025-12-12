# frozen_string_literal: true

module ApplicationHelper
  def role_badge_class(role)
    case role.to_s
    when 'admin'
      'bg-danger'
    when 'manager'
      'bg-warning text-dark'
    when 'customer'
      'bg-info'
    else
      'bg-secondary'
    end
  end
end
