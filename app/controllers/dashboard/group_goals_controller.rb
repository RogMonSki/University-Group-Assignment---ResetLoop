# frozen_string_literal: true

module Dashboard
  # Simple create/list flow for groups and goals owned by the current user.
  class GroupGoalsController < ApplicationController
    before_action :authenticate_user!
    before_action :set_owned_group, only: :add_goal

    def show
      @group = Group.new
      @goal = Goal.new
      @groups = current_user.owned_groups.includes(:group_goals).order(created_at: :desc)
      @goals = Goal.where(owner: @groups).includes(:owner).order(created_at: :desc)
    end

    def create
      group_name = group_goal_params[:group_name].to_s.strip
      goal_title = group_goal_params[:goal_title].to_s.strip
      goal_description = group_goal_params[:goal_description].to_s.strip

      if group_name.blank? || goal_title.blank?
        return redirect_to(
          dashboard_group_goals_path,
          alert: 'Group name and goal title are required.'
        )
      end

      group = current_user.owned_groups.create!(name: group_name, user_count: 1)
      group.group_goals.create!(
        title: goal_title,
        description: goal_description,
        status: false
      )

      redirect_to dashboard_group_goals_path, notice: 'Group and goal created successfully.'
    rescue ActiveRecord::RecordInvalid => e
      redirect_to dashboard_group_goals_path, alert: e.record.errors.full_messages.to_sentence
    end

    def add_goal
      goal_title = add_goal_params[:goal_title].to_s.strip
      goal_description = add_goal_params[:goal_description].to_s.strip

      if goal_title.blank?
        return redirect_to(
          dashboard_group_goals_path,
          alert: 'Goal title is required.'
        )
      end

      @group.group_goals.create!(
        title: goal_title,
        description: goal_description,
        status: false
      )

      redirect_to dashboard_group_goals_path, notice: 'Goal added successfully.'
    rescue ActiveRecord::RecordInvalid => e
      redirect_to dashboard_group_goals_path, alert: e.record.errors.full_messages.to_sentence
    end

    private

    def group_goal_params
      params.require(:group_goal).permit(:group_name, :goal_title, :goal_description)
    end

    def add_goal_params
      params.require(:group_goal).permit(:group_id, :goal_title, :goal_description)
    end

    def set_owned_group
      @group = current_user.owned_groups.find(add_goal_params[:group_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to dashboard_group_goals_path, alert: 'Group not found.'
    end
  end
end
