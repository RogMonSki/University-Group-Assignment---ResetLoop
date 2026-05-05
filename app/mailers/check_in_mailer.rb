# frozen_string_literal: true

# Notifies users when their check-in is flagged for deletion.
class CheckInMailer < ApplicationMailer
  def deletion_notice(check_in)
    @check_in = check_in
    @user = check_in.user

    mail(
      to: @user.email,
      subject: 'Your check-in has been flagged for deletion'
    )
  end
end
