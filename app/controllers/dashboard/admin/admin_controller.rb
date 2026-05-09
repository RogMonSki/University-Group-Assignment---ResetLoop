# frozen_string_literal: true

require 'csv'

module Dashboard
  module Admin
    # Handles the admin dashboard view and interest journey tracking.
    class AdminController < ApplicationController
      before_action :authenticate_user!

      def show
        authorize! :show, :admin_dashboard
        load_dashboard_data
        load_check_ins
        render 'dashboard/privileged/show'
      end

      def journey
        authorize! :show, :admin_dashboard
        @interest = Content::Interest.find(params[:id])
        @page_visits = Analytics::PageVisit.where(ip_address: @interest.ip_address).order(:created_at)
        render 'dashboard/admin/journey'
      end

      def export_registrations
        authorize! :show, :admin_dashboard
        interests = Content::Interest.order(created_at: :desc)

        csv_data = CSV.generate(headers: true) do |csv|
          csv << %w[Username Email Phone Details IP_Address Created_At]
          interests.find_each do |interest|
            csv << [
              interest.username,
              interest.email,
              interest.phone,
              interest.details,
              interest.ip_address,
              interest.created_at.iso8601
            ]
          end
        end

        respond_to do |format|
          format.csv do
            send_data csv_data, filename: "registrations-#{Date.current}.csv"
          end
        end
      end

      private

      def load_dashboard_data
        @users = User.order(created_at: :desc).limit(100)
        @pending_faqs = Content::Faq.where(visible: false).order(:id).paginate(page: params[:pending_page] || 1,
                                                                               per_page: 10)
        @visible_faqs = Content::Faq.where(visible: true).order(:id).paginate(page: params[:visible_page] || 1,
                                                                              per_page: 10)
        @reviews = Content::Review.where(priority: 0).order(created_at: :desc)
        @featured_reviews = Content::Review.where.not(priority: 0).order(priority: :asc)
        @interests = Content::Interest.order(created_at: :desc).paginate(page: params[:page] || 1, per_page: 10)
        @personal_charters = Charter.where(solo: true).includes(:user).order(created_at: :desc)
        load_groups
      end

      def load_groups
        @groups = Core::Group.includes(:owner, :group_memberships, :members).order(created_at: :desc)
      end

      def load_check_ins
        @check_in_date = parsed_check_in_date
        @check_ins = CheckIn.includes(:user).where(created_at: @check_in_date.all_day).order(created_at: :desc)
      end

      def parsed_check_in_date
        return Date.current if params[:date].blank?

        Date.parse(params[:date])
      rescue ArgumentError
        Date.current
      end
    end
  end
end
