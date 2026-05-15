# frozen_string_literal: true

module Dashboard
  module Customer
    # Manages groups: creation, dashboard, invite links, and member management.
    # rubocop:disable Metrics/ClassLength
    class GroupsController < ApplicationController
      include Dashboard::Customer::GroupWarnings

      before_action :authenticate_user!
      before_action :set_group, only: %i[show invite regenerate_invite remove_member destroy warn_member]
      before_action :require_group_leader!, only: %i[invite regenerate_invite remove_member]

      def index
        authorize! :show, :customer_dashboard
        @groups = current_user.all_groups
      end

      def show
        authorize! :show, :customer_dashboard
        return unless @group.charter

        load_group_check_ins
        load_reported_check_in_ids
      end

      def new
        authorize! :show, :customer_dashboard
        @group = Core::Group.new
      end

      def create
        authorize! :show, :customer_dashboard
        @group = Core::Group.new(group_params.merge(owner: current_user))

        if @group.save
          redirect_to dashboard_customer_group_path(@group), notice: 'Group created successfully!'
        else
          render :new, status: :unprocessable_content
        end
      end

      def invite
        authorize! :show, :customer_dashboard
        @invite_url = join_dashboard_customer_groups_url(token: @group.invite_token)
      end

      def regenerate_invite
        authorize! :regenerate_invite, @group
        @group.regenerate_invite_token!
        redirect_to invite_dashboard_customer_group_path(@group), notice: 'Invite link regenerated.'
      end

      def remove_member
        authorize! :remove_member, @group
        user = User.find(params.expect(:user_id))
        if user == @group.owner
          return redirect_to dashboard_customer_group_path(@group),
                             alert: 'Cannot remove the group owner.'
        end

        membership = @group.group_memberships.find_by(user: user)
        return redirect_to dashboard_customer_group_path(@group), alert: 'Member not found.' unless membership

        membership.destroy
        redirect_to dashboard_customer_group_path(@group), notice: "#{user.name} has been removed from the group."
      end

      def join
        authorize! :show, :customer_dashboard
        group = Core::Group.find_by(invite_token: params[:token])
        return redirect_to dashboard_customer_path, alert: 'Invalid or expired invite link.' unless group

        unless user_signed_in?
          store_location_for(:user, join_dashboard_customer_groups_url(token: params[:token]))
          return redirect_to new_user_session_path, notice: 'Please sign in to join the group.'
        end
        handle_join(group)
      end

      def destroy
        authorize! :destroy, @group
        @group.destroy
        redirect_to dashboard_admin_path, notice: 'Group was successfully deleted.'
      end

      def warn_member
        authorize! :manage, @group
        user = User.find(params.expect(:user_id))
        if user == @group.owner
          warn_leader(@group, user)
        else
          warn_regular_member(@group, user)
        end
      end

      private

      def set_group
        @group = Core::Group.find(params.expect(:id))
        return if @group.member?(current_user) || current_user.admin?

        redirect_to dashboard_customer_path, alert: 'You are not a member of this group.'
      end

      def require_group_leader!
        return if @group.owner == current_user || current_user.admin?

        redirect_to dashboard_customer_group_path(@group), alert: 'Only the group leader can do that.'
      end

      def handle_join(group)
        if group.member?(current_user)
          return redirect_to dashboard_customer_group_path(group), notice: 'You are already a member of this group.'
        end

        membership = group.group_memberships.build(user: current_user)
        if membership.save
          redirect_to dashboard_customer_group_path(group), notice: "You have joined #{group.name}!"
        else
          redirect_to dashboard_customer_path, alert: membership.errors.full_messages.to_sentence
        end
      end

      def group_params
        params.expect(group: [:name])
      end

      def load_group_check_ins
        @group_check_ins = CheckIn.joins(:goals)
                                  .where(goals: { owner_type: 'Charter', owner_id: @group.charter.id })
                                  .visible_in_feed
                                  .within_retention(current_user.user_subscriptions&.retention_days || 7)
                                  .order(created_at: :desc)
                                  .limit(20)
                                  .includes(:user, :goals, media_attachment: :blob)
                                  .distinct
      end

      def load_reported_check_in_ids
        @reported_check_in_ids = ContentReport.where(
          user: current_user,
          check_in_id: @group_check_ins.map(&:id)
        ).pluck(:check_in_id)
      end
      # rubocop:enable Metrics/ClassLength
    end
  end
end
