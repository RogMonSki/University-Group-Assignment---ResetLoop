# frozen_string_literal: true

module Dashboard
  # Handles creation of personal charters (solo or group)
  class ChartersController < ApplicationController
    before_action :authenticate_user!

    def new
      authorize! :show, :customer_dashboard
      @charter = current_user.owned_groups.build
      @charter.group_goals.build
    end

    def create
      authorize! :show, :customer_dashboard
      @charter = current_user.owned_groups.build(charter_params)
      set_charter_name
      @charter.user_count = 1

      if @charter.save
        redirect_to dashboard_customer_path, notice: 'Charter created successfully!'
      else
        @charter.group_goals.build if @charter.group_goals.empty?
        render :new, status: :unprocessable_content
      end
    end

    private

    def set_charter_name
      return if charter_params[:charter_type] == 'group' && charter_params[:name].present?

      @charter.name = "#{current_user.name}'s Charter"
    end

    def charter_params
      params.expect(
        group: [:charter_type,
                :name,
                { group_goals_attributes: %i[id title description _destroy] }]
      )
    end
  end
end
