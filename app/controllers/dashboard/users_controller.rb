# frozen_string_literal: true

module Dashboard
  class UsersController < ApplicationController
    before_action :authenticate_user!
    before_action :set_user, only: [:destroy]

    def new
      authorize! :create, User
      @user = User.new
    end

    def create
      authorize! :create, User
      @user = User.new(user_params)

      if @user.save
        redirect_to dashboard_admin_path, notice: 'User was successfully created.'
      else
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      authorize! :destroy, @user
      @user.destroy
      redirect_to dashboard_admin_path, notice: 'User was successfully deleted.'
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.require(:user).permit(:email, :password, :password_confirmation, :role)
    end
  end
end
