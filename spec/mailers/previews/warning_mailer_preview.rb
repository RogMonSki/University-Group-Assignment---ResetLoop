# frozen_string_literal: true

# Preview all emails at http://localhost:3000/rails/mailers/warning_mailer
class WarningMailerPreview < ActionMailer::Preview
  def warning_notice
    user = User.first || User.new(name: 'Preview User', email: 'preview@example.com')
    WarningMailer.warning_notice(user, 'Preview Group')
  end

  def removal_notice
    user = User.first || User.new(name: 'Preview User', email: 'preview@example.com')
    WarningMailer.removal_notice(user, 'Preview Group')
  end
end
