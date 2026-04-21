# frozen_string_literal: true

module Dashboard
  module Charters
    # Handles toggling goal completion status within charters
    class GoalsController < ApplicationController
      before_action :authenticate_user!
      before_action :set_charter_and_goal

      def update
        authorize! :show, :customer_dashboard
        @goal.update!(status: !@goal.status)

        respond_to do |format|
          format.turbo_stream { render_turbo_stream }
          format.html { redirect_to dashboard_charter_path(@charter) }
        end
      end

      private

      def set_charter_and_goal
        @charter = Group.find(params[:charter_id])

        unless @charter.owner == current_user || current_user.admin?
          redirect_to dashboard_customer_path, alert: 'You are not authorized to modify this goal.'
          return
        end
        @goal = @charter.group_goals.find(params[:id])
      end

      def render_turbo_stream
        render turbo_stream: turbo_stream.replace(
          @goal,
          partial: 'dashboard/charters/goal_item',
          locals: { goal: @goal, charter: @charter }
        )
      end
    end
  end
end
