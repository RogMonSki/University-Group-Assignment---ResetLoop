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
        @interest = Content::Interest.find(params.expect(:id))
        @page_visits = Analytics::PageVisit.where(ip_address: @interest.ip_address).order(:created_at)
        render 'dashboard/admin/journey'
      end

      def export_registrations
        authorize! :show, :admin_dashboard
        interests = Content::Interest.order(created_at: :desc)
        csv_data = generate_registrations_csv(interests)

        respond_to do |format|
          format.csv do
            send_data csv_data, filename: "registrations-#{Date.current}.csv"
          end
        end
      end

      private

      def load_dashboard_data
        @users = User.order(created_at: :desc).limit(100)
        load_faqs
        load_reviews
        @interests = Content::Interest.order(created_at: :desc).paginate(page: sanitize_page(params[:page]),
                                                                         per_page: 10)
        @personal_charters = Charter.where(solo: true).includes(:user).order(created_at: :desc)
        @group_charters = Charter.where(solo: false).includes(:group).order(created_at: :desc)
        load_groups
      end

      def load_faqs
        @pending_faqs = Content::Faq.where(visible: false).order(:id)
                                    .paginate(page: sanitize_page(params[:pending_page]), per_page: 10)
        @visible_faqs = Content::Faq.where(visible: true).order(:id)
                                    .paginate(page: sanitize_page(params[:visible_page]), per_page: 10)
      end

      def load_reviews
        @reviews = Content::Review.where(priority: 0).order(created_at: :desc)
                                  .paginate(page: sanitize_page(params[:reviews_page]), per_page: 10)
        @featured_reviews = Content::Review.where.not(priority: 0).order(priority: :asc)
                                           .paginate(page: sanitize_page(params[:featured_reviews_page]), per_page: 10)
      end

      def generate_registrations_csv(interests)
        CSV.generate(headers: true) do |csv|
          csv << %w[Username Email Phone Details IP_Address Created_At]
          interests.find_each { |interest| csv << registration_row(interest) }
        end
      end

      def registration_row(interest)
        [
          interest.username,
          interest.email,
          interest.phone,
          interest.details,
          interest.ip_address,
          interest.created_at.iso8601
        ]
      end

      def load_groups
        @groups = Core::Group.includes(:owner, :group_memberships, :members).order(created_at: :desc)
      end

      def load_check_ins
        @check_in_date = parsed_check_in_date
        @check_ins = CheckIn.includes(:user).where(created_at: @check_in_date.all_day).order(created_at: :desc)
        @reported_check_ins = CheckIn.reported_for_review.includes(:user).order(reports_count: :desc)
      end

      def parsed_check_in_date
        return Date.current if params[:date].blank?

        Date.parse(params[:date])
      rescue ArgumentError
        Date.current
      end

      def sanitize_page(param)
        page = param.to_i
        page.positive? ? page : 1
      end
    end
  end
end
