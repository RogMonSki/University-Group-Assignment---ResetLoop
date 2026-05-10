# frozen_string_literal: true

module Dashboard
  module Customer
    module Charters
      # Handles toggling goal completion status within charters
      class GoalsController < ApplicationController
        before_action :authenticate_user!
        before_action :set_charter_and_goal

        # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
        def update
          authorize! :show, :customer_dashboard

          if @charter.reset? && @charter.completed?
            redirect_to dashboard_customer_path, alert: 'This reset charter is completed and cannot be modified.'
            return
          end

          @goal.update!(status: !@goal.status)

          if @charter.reset? && @charter.goals.reload.all?(&:status)
            @charter.update!(completed_at: Time.current)
            flash[:notice] = 'Reset complete! Your original charter is back — well done!'
            redirect_to dashboard_customer_path
          else
            respond_to do |format|
              format.turbo_stream { render_turbo_stream }
              format.html { redirect_to redirect_path_for_charter }
            end
          end
        end
        # rubocop:enable Metrics/AbcSize, Metrics/MethodLength

        def redirect_to_dashboard_with_celebration
          message = 'Reset complete! Your original charter is back — well done!'
          respond_to do |format|
            format.html { redirect_to dashboard_customer_path, notice: message }
            format.turbo_stream { redirect_to dashboard_customer_path, notice: message }
          end
        end

        private

        def set_charter_and_goal
          @charter = Charter.find(params[:charter_id])

          unless authorized_for_charter?
            redirect_to dashboard_customer_path, alert: 'You are not authorized to modify this goal.'
            return
          end

          @goal = @charter.goals.find(params[:id])
        end

        def authorized_for_charter?
          return true if current_user.admin?
          return true if @charter.solo? && @charter.user == current_user
          return true if !@charter.solo? && @charter.group&.member?(current_user)

          false
        end

        def redirect_path_for_charter
          if @charter.solo?
            dashboard_customer_charter_path(@charter)
          else
            dashboard_customer_group_group_charter_path(@charter.group)
          end
        end

        def render_turbo_stream
          render turbo_stream: turbo_stream_updates
        end

        # rubocop:disable Metrics/MethodLength
        def turbo_stream_updates
          [
            turbo_stream.replace(
              @goal,
              partial: 'dashboard/customer/charters/goal_item',
              locals: { goal: @goal, charter: @charter }
            ),
            turbo_stream.replace(
              helpers.dom_id(@charter, :progress),
              partial: 'dashboard/customer/charters/progress_bar',
              locals: { charter: @charter }
            )
          ]
        end
        # rubocop:enable Metrics/MethodLength
      end
    end
  end
end
