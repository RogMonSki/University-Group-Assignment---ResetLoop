# frozen_string_literal: true

module Dashboard
  # Handles creation and management of personal charters (solo or group)
  class ChartersController < ApplicationController
    before_action :authenticate_user!
    before_action :set_charter, only: %i[show edit update destroy]

    def index
      authorize! :show, :customer_dashboard
      @charters = current_user.owned_groups.includes(:group_goals).reject(&:solo_charter?)
    end

    def show
      authorize! :show, :customer_dashboard
    end

    def new
      authorize! :show, :customer_dashboard
      @has_solo_charter = current_user.has_solo_charter?
      @charter = current_user.owned_groups.build
      @charter.group_goals.build
    end

    def edit
      authorize! :show, :customer_dashboard
      @charter.group_goals.build if @charter.group_goals.empty?
    end

    def create
      authorize! :show, :customer_dashboard
      @charter = build_charter

      if @charter.save
        redirect_to dashboard_customer_path, notice: 'Charter created successfully!'
      else
        @has_solo_charter = current_user.has_solo_charter?
        @charter.group_goals.build if @charter.group_goals.empty?
        render :new, status: :unprocessable_content
      end
    end

    def update
      authorize! :show, :customer_dashboard
      if @charter.update(charter_params)
        redirect_path = current_user.admin? ? dashboard_admin_path : dashboard_charter_path(@charter)
        redirect_to redirect_path, notice: 'Charter updated successfully!'
      else
        @charter.group_goals.build if @charter.group_goals.empty?
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      authorize! :manage, Group
      
      @charter.destroy
      redirect_to dashboard_admin_path, notice: 'Charter deleted successfully.'
    end

    private

    def set_charter
      @charter = Group.find(params[:id])

      unless @charter.owner == current_user || current_user.admin?
        redirect_to dashboard_customer_path, alert: 'You are not authorized to access this charter.'
      end
    end

    def build_charter
      charter = current_user.owned_groups.build(charter_params)
      assign_charter_name(charter)
      charter.user_count = 1
      charter
    end

    def assign_charter_name(charter)
      return if charter_params[:charter_type] == 'group' && charter_params[:name].present?

      charter.name = "#{current_user.name}'s Charter"
    end

    def charter_params
      params.expect(
        group: [:charter_type,
                :name,
                { group_goals_attributes: [%i[id title description _destroy]] }]
      )
    end
  end
end
