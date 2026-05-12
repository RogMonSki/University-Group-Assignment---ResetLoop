# frozen_string_literal: true

module Dashboard
  module Customer
    # Handles solo charter creation and management from the customer dashboard.
    # rubocop:disable Metrics/ClassLength
    class ChartersController < ApplicationController
      before_action :authenticate_user!
      before_action :set_charter, only: %i[show edit update]

      def show
        authorize! :show, :customer_dashboard
      end

      def new
        authorize! :show, :customer_dashboard
        @charter = Charter.new(solo: true, user: current_user)
        @charter.goals.build
      end

      def new_reset
        authorize! :show, :customer_dashboard
        @active_charter = current_user.active_charter
        return redirect_to(dashboard_customer_path, alert: 'No existing charter to reset.') unless @active_charter

        setup_reset_charter_form
      end

      def edit
        authorize! :show, :customer_dashboard
        @charter.goals.build if @charter.goals.empty?
      end

      def create
        authorize! :create, Charter
        @charter = build_solo_charter

        if @charter.save
          redirect_to dashboard_customer_path, notice: 'Charter created successfully!'
        else
          @charter.goals.build if @charter.goals.empty?
          render :new, status: :unprocessable_content
        end
      end

      def create_reset
        authorize! :create, Charter
        @charter = build_reset_charter

        if @charter.save
          current_user.update!(reset_flag: false)
          redirect_to dashboard_customer_path, notice: 'Reset charter created successfully!'
        else
          @charter.goals.build if @charter.goals.empty?
          @active_charter = current_user.active_charter
          render :new_reset, status: :unprocessable_content
        end
      end

      def skip_reset
        authorize! :show, :customer_dashboard
        current_user.reset_charters.incomplete.destroy_all
        current_user.update!(reset_flag: false)
        redirect_to dashboard_customer_path, notice: 'Welcome back! Your original charter is restored.'
      end

      def update
        authorize! :update, @charter
        if @charter.update(charter_params)
          redirect_path = current_user.admin? ? dashboard_admin_path : dashboard_customer_charter_path(@charter)
          redirect_to redirect_path, notice: 'Charter updated successfully!'
        else
          @charter.goals.build if @charter.goals.empty?
          render :edit, status: :unprocessable_content
        end
      end

      def destroy
        charter = Charter.solo.find(params.expect(:id))
        authorize! :destroy, charter

        if charter.destroy
          CharterMailer.deletion_notice(charter.user, charter.name).deliver_later
          redirect_to dashboard_admin_path, notice: 'Charter deleted successfully!'
        else
          redirect_to dashboard_admin_path, alert: 'Failed to delete charter.'
        end
      end

      private

      def set_charter
        @charter = Charter.find(params.expect(:id))
        return if @charter.user == current_user || current_user.admin?

        redirect_to dashboard_customer_path, alert: 'You are not authorized to access this charter.'
      end

      def build_solo_charter
        Charter.new(
          charter_params.except(:charter_type).merge(
            solo: true,
            user: current_user,
            name: "#{current_user.name}'s Charter"
          )
        )
      end

      def setup_reset_charter_form
        @charter = Charter.new(solo: true, user: current_user, reset: true,
                               name: "#{current_user.name}'s Charter")
        @charter.goals.build
      end

      def build_reset_charter
        Charter.new(
          charter_params.except(:charter_type).merge(
            solo: true,
            user: current_user,
            name: "#{current_user.name}'s Charter",
            reset: true
          )
        )
      end

      # rubocop:disable Rails/StrongParametersExpect
      # require.permit is used here because params.expect does not correctly
      # handle nested attributes with arbitrary keys (e.g., '0', '1').
      def charter_params
        params.require(:charter).permit(:charter_type, :name, goals_attributes: %i[id title description _destroy])
      end
      # rubocop:enable Rails/StrongParametersExpect
    end
    # rubocop:enable Metrics/ClassLength
  end
end
