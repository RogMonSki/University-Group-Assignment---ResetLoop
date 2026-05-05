# frozen_string_literal: true

# Notifies users when their charter is deleted by an administrator.
class CharterMailer < ApplicationMailer
  def deletion_notice(user, charter_name)
    @user = user
    @charter_name = charter_name

    mail(
      to: @user.email,
      subject: 'Your charter has been deleted'
    )
  end
end
