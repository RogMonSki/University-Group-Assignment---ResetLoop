# frozen_string_literal: true

module Dashboard
  module Customer
    # Extracted warning logic for group members and leaders.
    module GroupWarnings
      extend ActiveSupport::Concern

      private

      # rubocop:disable Rails/SkipsModelValidations -- atomic counter update
      def warn_leader(group)
        group.update_column(:leader_warnings_count, group.leader_warnings_count + 1)

        unless leader_threshold_met?(group)
          return redirect_to dashboard_admin_path,
                             notice: "Warning issued to leader of #{group.name}."
        end

        handle_leader_removal(group)
      end

      def warn_regular_member(group, user)
        membership = group.group_memberships.find_by(user: user)
        return redirect_to dashboard_admin_path, alert: 'Member not found.' unless membership

        membership.update_column(:warnings_count, membership.warnings_count + 1)

        if membership.warnings_count >= Core::Group::WARNINGS_BEFORE_REMOVAL
          membership.destroy
          redirect_to dashboard_admin_path,
                      notice: "#{user.name} has been removed from #{group.name} due to warnings."
        else
          redirect_to dashboard_admin_path, notice: "Warning issued to #{user.name}."
        end
      end
      # rubocop:enable Rails/SkipsModelValidations

      def leader_threshold_met?(group)
        group.leader_warnings_count >= Core::Group::WARNINGS_BEFORE_REMOVAL
      end

      def handle_leader_removal(group)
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
