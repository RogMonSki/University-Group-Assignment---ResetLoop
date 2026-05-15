# frozen_string_literal: true

module Dashboard
  module Customer
    module Groups
      # Handles the single charter that belongs to a group.
      class ChartersController < ApplicationController
        before_action :authenticate_user!
        before_action :set_group
        before_action :set_charter, only: %i[show edit update destroy focus_goal]
        before_action :require_group_leader!, only: %i[new create edit update]
        before_action :require_group_member!, only: :focus_goal

        def show
          authorize! :show, :customer_dashboard
        end

        def new
          authorize! :show, :customer_dashboard
          if @group.charter.present?
            redirect_to dashboard_customer_group_group_charter_path(@group),
                        alert: 'This group already has a charter.'
            return
          end
          @charter = @group.build_charter(solo: false)
          @charter.goals.build
        end

        def edit
          authorize! :show, :customer_dashboard
          @charter.goals.build if @charter.goals.empty?
        end

        def create
          authorize! :show, :customer_dashboard
          @charter = @group.build_charter(charter_params.merge(solo: false))

          if @charter.save
            redirect_to dashboard_customer_group_group_charter_path(@group),
                        notice: 'Group charter created successfully!'
          else
            @charter.goals.build if @charter.goals.empty?
            render :new, status: :unprocessable_content
          end
        end

        def update
          authorize! :show, :customer_dashboard
          if @charter.update(charter_params)
            redirect_to charter_redirect_path,
                        notice: 'Charter updated successfully!'
          else
            @charter.goals.build if @charter.goals.empty?
            render :edit, status: :unprocessable_content
          end
        end

        def destroy
          authorize! :destroy, @charter
          if @charter.destroy
            if @group.owner
              CharterMailer.deletion_notice(@group.owner, @charter.name).deliver_later
            end
            redirect_to dashboard_admin_path, notice: 'Group charter deleted successfully!'
          else
            redirect_to dashboard_admin_path, alert: 'Failed to delete group charter.'
          end
        end

        def focus_goal
          authorize! :show, :customer_dashboard
          goal = @charter.goals.find(params.expect(:goal_id))
          current_user_membership.toggle_goal_focus!(goal.id)

          redirect_to dashboard_customer_group_group_charter_path(@group)
        end

        private

        def set_group
          @group = Core::Group.find(params.expect(:group_id))
          return if @group.member?(current_user) || current_user.admin?

          redirect_to dashboard_customer_path, alert: 'You are not a member of this group.'
        end

        def set_charter
          @charter = @group.charter
          redirect_to dashboard_customer_group_path(@group), alert: 'No charter exists for this group.' unless @charter
        end

        def require_group_leader!
          return if @group.owner == current_user || current_user.admin?

          redirect_to dashboard_customer_group_path(@group), alert: 'Only the group leader can manage the charter.'
        end

        def require_group_member!
          return if current_user_membership.present?

          redirect_to dashboard_customer_group_path(@group), alert: 'Only group members can prioritise goals.'
        end

        def current_user_membership
          return @current_user_membership if defined?(@current_user_membership)

          @current_user_membership = @group.group_memberships.find_by(user: current_user)
        end

        def charter_params
          params.expect(
            charter: [:name,
                      { goals_attributes: {} }]
          )
        end

        def charter_redirect_path
          if current_user.admin?
            dashboard_admin_path
          else
            dashboard_customer_group_group_charter_path(@group)
          end
        end
      end
    end
  end
end
