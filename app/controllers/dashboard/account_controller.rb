# frozen_string_literal: true

module Dashboard
  # Allows customers to view and update their own account settings.
  class AccountController < ApplicationController
    before_action :authenticate_user!

    def show
      authorize! :show, :account_settings
    end

    def edit_name
      authorize! :show, :account_settings
    end

    def edit_email
      authorize! :show, :account_settings
    end

    def edit_password
      authorize! :show, :account_settings
    end

    def update_name
      authorize! :show, :account_settings
      update_field(:name, params[:name], params[:name_confirmation], :edit_name)
    end

    def update_email
      authorize! :show, :account_settings
      update_field(:email, params[:email], params[:email_confirmation], :edit_email)
    end

    def update_password
      authorize! :show, :account_settings
      password = params[:password]
      confirmation = params[:password_confirmation]
      return mismatch_error(:edit_password, 'Password') if password != confirmation

      perform_password_update(password, confirmation)
    end

    def edit_reminders
      authorize! :show, :account_settings
    end

    def update_reminders
      authorize! :show, :account_settings

      clean_reminder_params!
      if current_user.update(reminder_params)
        redirect_to dashboard_account_path, notice: 'Reminders were successfully updated.'
      else
        flash.now[:alert] = current_user.errors.full_messages.join(', ')
        render :edit_reminders, status: :unprocessable_content
      end
    end

    private

    def perform_password_update(password, confirmation)
      if current_user.update(password: password, password_confirmation: confirmation)
        bypass_sign_in(current_user)
        redirect_to dashboard_account_path, notice: 'Password was successfully updated.'
      else
        flash.now[:alert] = current_user.errors.full_messages.join(', ')
        render :edit_password, status: :unprocessable_content
      end
    end

    def update_field(field, value, confirmation, form)
      label = field.to_s.capitalize
      return mismatch_error(form, label) if value != confirmation

      if current_user.update(field => value)
        redirect_to dashboard_account_path, notice: "#{label} was successfully updated."
      else
        flash.now[:alert] = current_user.errors.full_messages.join(', ')
        render form, status: :unprocessable_content
      end
    end

    def clean_reminder_params!
      return unless params[:user].present? # rubocop:disable Rails/Blank

      %i[reminder_days charter_reminder_days].each do |key|
        params[:user][key] = Array(params[:user][key]).compact_blank if params[:user][key] # rubocop:disable Rails/StrongParametersExpect
      end
    end

    def reminder_params
      params.fetch(:user, {}).permit(
        :reminder_time, :charter_reminder_time,
        reminder_days: [], charter_reminder_days: []
      )
    end

    def mismatch_error(form, label)
      flash.now[:alert] = "#{label} and #{label.downcase} confirmation do not match."
      render form, status: :unprocessable_content
    end
  end
end
