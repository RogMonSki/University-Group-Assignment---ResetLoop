# frozen_string_literal: true

# Preview all emails at http://localhost:3000/rails/mailers/charter_mailer
class CharterMailerPreview < ActionMailer::Preview
  def deletion_notice
    user = User.first || User.new(name: 'Preview User', email: 'preview@example.com')
    CharterMailer.deletion_notice(user, "Preview User's Charter")
  end
end
