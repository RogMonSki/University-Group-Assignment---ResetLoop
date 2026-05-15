# frozen_string_literal: true

# Sends warning and removal notification emails to users when admins issue warnings.
class WarningMailer < ApplicationMailer
  def warning_notice(user, group_name)
    @user = user
    @group_name = group_name

    mail(
      to: @user.email,
      subject: "You have received a warning in #{sanitize_subject(@group_name)}"
    )
  end

  def removal_notice(user, group_name)
    @user = user
    @group_name = group_name

    mail(
      to: @user.email,
      subject: "You have been removed from #{sanitize_subject(@group_name)}"
    )
  end

  private

  def sanitize_subject(str)
    str.to_s.gsub(/[\r\n]/, '')
  end
end
