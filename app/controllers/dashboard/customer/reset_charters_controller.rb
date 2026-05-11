# frozen_string_literal: true

module Dashboard
  module Customer
    # Handles viewing completed reset charters and their associated check-ins.
    class ResetChartersController < ApplicationController
      before_action :authenticate_user!
      before_action :set_reset_charter, only: %i[show check_ins]

      def index
        authorize! :show, :customer_dashboard
        @reset_charters = current_user.reset_charters.completed.order(completed_at: :desc)
      end

      def show
        authorize! :show, :customer_dashboard
      end

      def check_ins
        authorize! :show, :customer_dashboard
        @check_ins = CheckIn.for_charter(@reset_charter, user: current_user)
      end

      private

      def set_reset_charter
        @reset_charter = current_user.reset_charters.find(params.expect(:id))
      end
    end
  end
end
