# frozen_string_literal: true

module Dashboard
  module Customer
    # Extracted warning logic for group members and leaders.
    module GroupWarnings
      extend ActiveSupport::Concern

      private

      def warn_leader(group, user)
        Core::Group.increment_counter(:leader_warnings_count, group.id) # rubocop:disable Rails/SkipsModelValidations
        group.reload

        if leader_threshold_met?(group)
          handle_leader_removal(group, user)
        else
          WarningMailer.warning_notice(user, group.name).deliver_later
          redirect_to dashboard_admin_path,
                      notice: "Warning issued to leader of #{group.name}."
        end
      end

      def warn_regular_member(group, user)
        membership = group.group_memberships.find_by(user: user)
        return redirect_to dashboard_admin_path, alert: 'Member not found.' unless membership

        Core::GroupMembership.increment_counter(:warnings_count, membership.id) # rubocop:disable Rails/SkipsModelValidations
        membership.reload

        handle_regular_member_warning(membership, group, user)
      end

      def handle_regular_member_warning(membership, group, user)
        if membership.warnings_count >= Core::Group::WARNINGS_BEFORE_REMOVAL
          WarningMailer.removal_notice(user, group.name).deliver_later
          membership.destroy
          redirect_to dashboard_admin_path,
                      notice: "#{user.name} has been removed from #{group.name} due to warnings."
        else
          WarningMailer.warning_notice(user, group.name).deliver_later
          redirect_to dashboard_admin_path, notice: "Warning issued to #{user.name}."
        end
      end

      def leader_threshold_met?(group)
        group.leader_warnings_count >= Core::Group::WARNINGS_BEFORE_REMOVAL
      end

      def handle_leader_removal(group, user)
        WarningMailer.removal_notice(user, group.name).deliver_later
        if group.members.exists?
          group.transfer_ownership!
          redirect_to dashboard_admin_path,
                      notice: "Leader of #{group.name} has been removed. Ownership transferred."
        else
          group.destroy
          redirect_to dashboard_admin_path,
                      notice: "#{group.name} has been deleted — no remaining members."
        end
      end
    end
  end
end
