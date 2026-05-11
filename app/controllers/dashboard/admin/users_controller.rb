# frozen_string_literal: true

module Dashboard
  module Admin
    # Manages user CRUD operations within the admin dashboard.
    class UsersController < ApplicationController
      before_action :authenticate_user!
      before_action :set_user, only: %i[edit update destroy ban]

      def new
        authorize! :create, User
        @user = User.new
      end

      def account
        authorize! :show, :account
      end

      def edit
        authorize! :update, @user
      end

      def create
        authorize! :create, User
        @user = User.new(user_params)

        if @user.save
          redirect_to dashboard_admin_path, notice: 'User was successfully created.'
        else
          render :new, status: :unprocessable_content
        end
      end

      def update
        authorize! :update, @user

        if @user.update(user_params_for_update)
          redirect_to dashboard_admin_path, notice: 'User was successfully updated.'
        else
          render :edit, status: :unprocessable_content
        end
      end

      def destroy
        authorize! :destroy, @user
        @user.destroy
        redirect_to dashboard_admin_path, notice: 'User was successfully deleted.'
      end

      def ban
        authorize! :update, @user
        @user.update!(banned: !@user.banned?)
        status = @user.banned? ? 'banned' : 'unbanned'
        redirect_to dashboard_admin_path, notice: "User was successfully #{status}."
      end

      private

      def set_user
        @user = User.find(params.expect(:id))
      end

      def user_params
        params.expect(user: %i[email password password_confirmation role])
      end

      def user_params_for_update
        permitted = params.expect(user: %i[email password password_confirmation role])
        if permitted[:password].blank? && permitted[:password_confirmation].blank?
          permitted.except(:password, :password_confirmation)
        else
          permitted
        end
      end
    end
  end
end
