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

      if params[:name] != params[:name_confirmation]
        flash.now[:alert] = 'Name and name confirmation do not match.'
        render :edit_name, status: :unprocessable_content
        return
      end

      if current_user.update(name: params[:name])
        redirect_to dashboard_account_path, notice: 'Name was successfully updated.'
      else
        flash.now[:alert] = current_user.errors.full_messages.join(', ')
        render :edit_name, status: :unprocessable_content
      end
    end

    def update_email
      authorize! :show, :account_settings

      if params[:email] != params[:email_confirmation]
        flash.now[:alert] = 'Email and email confirmation do not match.'
        render :edit_email, status: :unprocessable_content
        return
      end

      if current_user.update(email: params[:email])
        redirect_to dashboard_account_path, notice: 'Email was successfully updated.'
      else
        flash.now[:alert] = current_user.errors.full_messages.join(', ')
        render :edit_email, status: :unprocessable_content
      end
    end

    def update_password
      authorize! :show, :account_settings

      if params[:password] != params[:password_confirmation]
        flash.now[:alert] = 'Password and password confirmation do not match.'
        render :edit_password, status: :unprocessable_content
        return
      end

      if current_user.update(password: params[:password], password_confirmation: params[:password_confirmation])
        bypass_sign_in(current_user)
        redirect_to dashboard_account_path, notice: 'Password was successfully updated.'
      else
        flash.now[:alert] = current_user.errors.full_messages.join(', ')
        render :edit_password, status: :unprocessable_content
      end
    end
  end
end
