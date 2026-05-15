# frozen_string_literal: true

# Defines tab configurations for the privileged dashboard views.
# Add, remove, or reorder tabs and cards here to customize what each role sees.
# rubocop:disable Metrics/ModuleLength
module DashboardHelper
  ALLOWED_LOCALS = %i[
<<<<<<< HEAD
    @users @pending_faqs @visible_faqs @groups @check_ins @check_in_date
    @reported_check_ins
    @group_charters @personal_charters @landing_geo_stats @registration_stats @subscription_counts
=======
    @users @pending_faqs @visible_faqs @reviews @featured_reviews @groups @check_ins @check_in_date
    @reported_check_ins @interests
    @personal_charters @landing_geo_stats @registration_stats @subscription_counts
>>>>>>> 212949cf54f1124c960b668e623c42525f681332
    @total_users @active_counts @total_groups @unique_group_owners @avg_group_size
    @groups_by_size @groups_by_week @groups_by_month @pricing_counts
    @total_pricing_clicks @pricing_clicks_today @total_charters @charters_by_week
    @charters_by_month @total_non_reset_charters @non_reset_charters_by_week
    @non_reset_charters_by_month @total_reset_charters @total_incomplete_reset_charters
    @total_completed_reset_charters @incomplete_reset_by_week @incomplete_reset_by_month
    @completed_reset_by_week @completed_reset_by_month @check_ins_over_time
  ].freeze

  def dashboard_tabs
    if admin_dashboard?
      admin_tabs
    else
      manager_tabs
    end
  end

  def dashboard_title
    admin_dashboard? ? 'Admin Dashboard' : 'Manager Dashboard'
  end

  def dashboard_subtitle
    if admin_dashboard?
      'Manage users, content, and platform operations'
    else
      'Analytics and metrics overview'
    end
  end

  def admin_dashboard?
    controller.is_a?(Dashboard::Admin::AdminController)
  end

  def manager_dashboard?
    controller.is_a?(Dashboard::Manager::ManagerController)
  end

  def resolve_card_locals(card)
    return {} unless card[:locals]

    card[:locals].transform_values do |value|
      if value.is_a?(Symbol) && value.to_s.start_with?('@') && ALLOWED_LOCALS.include?(value)
        instance_variable_get(value)
      else
        value
      end
    end
  end

  private

  # rubocop:disable Metrics/MethodLength
  def admin_tabs
    [
      {
        id: :users,
        label: 'Users',
        icon: 'bi-people-fill',
        cards: [
          { partial: 'dashboard/admin/users', cols: 'col-lg-6',
            locals: { users: :@users } }
        ]
      },
      {
        id: :content,
        label: 'Content',
        icon: 'bi-file-earmark-text',
        cards: [
          { partial: 'dashboard/admin/questions', cols: 'col-lg-6',
            locals: { pending_faqs: :@pending_faqs, visible_faqs: :@visible_faqs } },
          { partial: 'dashboard/admin/reviews', cols: 'col-lg-6',
            locals: { reviews: :@reviews, featured_reviews: :@featured_reviews } }
        ]
      },
      {
        id: :registrations,
        label: 'Registrations',
        icon: 'bi-person-plus-fill',
        cards: [
          { partial: 'dashboard/admin/registrations', cols: 'col-lg-6',
            locals: { interests: :@interests } }
        ]
      },
      {
        id: :groups,
        label: 'Groups',
        icon: 'bi-people-fill',
        cards: [
          { partial: 'dashboard/admin/groups', cols: 'col-12',
            locals: { groups: :@groups } }
        ]
      },
      {
        id: :check_ins,
        label: 'Check-ins',
        icon: 'bi-journal-check',
        cards: [
          { partial: 'dashboard/admin/check_ins', cols: 'col-12',
            locals: { check_ins: :@check_ins, check_in_date: :@check_in_date,
                      reported_check_ins: :@reported_check_ins } }
        ]
      },
      {
        id: :charters,
        label: 'Charters',
        icon: 'bi-flag',
        cards: [
          { partial: 'dashboard/admin/charters', cols: 'col-12',
            locals: { personal_charters: :@personal_charters, group_charters: :@group_charters } }
        ]
      }
    ]
  end
  # rubocop:enable Metrics/MethodLength

  # rubocop:disable Metrics/MethodLength
  def manager_tabs
    [
      {
        id: :traffic,
        label: 'Traffic',
        icon: 'bi-graph-up',
        cards: [
          { partial: 'dashboard/manager/visits_over_time', cols: 'col-lg-6' },
          { partial: 'dashboard/manager/visits_by_location', cols: 'col-lg-6',
            locals: { stats: :@landing_geo_stats } }
        ]
      },
      {
        id: :registrations,
        label: 'Registrations',
        icon: 'bi-person-plus',
        cards: [
          { partial: 'dashboard/manager/registrations_over_time', cols: 'col-lg-6' },
          { partial: 'dashboard/manager/registrations_by_location', cols: 'col-lg-6',
            locals: { stats: :@registration_stats } }
        ]
      },
      {
        id: :subscriptions,
        label: 'Subscriptions',
        icon: 'bi-people',
        cards: [
          { partial: 'dashboard/manager/subscription_stats', cols: 'col-lg-6',
            locals: { counts: :@subscription_counts, total: :@total_users,
                      active_counts: :@active_counts } }
        ]
      },
      {
        id: :groups,
        label: 'Groups',
        icon: 'bi-people-fill',
        cards: [
          { partial: 'dashboard/manager/group_totals', cols: 'col-lg-4',
            locals: { total: :@total_groups, unique_owners: :@unique_group_owners,
                      avg_size: :@avg_group_size } },
          { partial: 'dashboard/manager/groups_by_size', cols: 'col-lg-4',
            locals: { groups_by_size: :@groups_by_size } },
          { partial: 'dashboard/manager/groups_over_time', cols: 'col-lg-8',
            locals: { by_week: :@groups_by_week, by_month: :@groups_by_month } }
        ]
      },
      {
        id: :engagement,
        label: 'Engagement',
        icon: 'bi-hand-index-thumb',
        cards: [
          { partial: 'dashboard/manager/feature_interests', cols: 'col-lg-4' },
          { partial: 'dashboard/manager/feature_shares', cols: 'col-lg-4' },
          { partial: 'dashboard/manager/pricing_interests', cols: 'col-lg-4',
            locals: { counts: :@pricing_counts, total: :@total_pricing_clicks,
                      today: :@pricing_clicks_today } }
        ]
      },
      {
        id: :charters,
        label: 'Charters',
        icon: 'bi-flag',
        cards: [
          { partial: 'dashboard/manager/charter_totals', cols: 'col-lg-4',
            locals: { total: :@total_charters } },
          { partial: 'dashboard/manager/charters_over_time', cols: 'col-lg-8',
            locals: { by_week: :@charters_by_week, by_month: :@charters_by_month } },
          { partial: 'dashboard/manager/non_reset_charter_totals', cols: 'col-lg-4',
            locals: { total: :@total_non_reset_charters } },
          { partial: 'dashboard/manager/non_reset_charters_over_time', cols: 'col-lg-8',
            locals: { by_week: :@non_reset_charters_by_week, by_month: :@non_reset_charters_by_month } },
          { partial: 'dashboard/manager/reset_charter_totals', cols: 'col-lg-4',
            locals: { total: :@total_reset_charters } },
          { partial: 'dashboard/manager/reset_charter_completion_totals', cols: 'col-lg-4',
            locals: { incomplete: :@total_incomplete_reset_charters } },
          { partial: 'dashboard/manager/reset_charter_completed_totals', cols: 'col-lg-4',
            locals: { completed: :@total_completed_reset_charters } },
          { partial: 'dashboard/manager/reset_charters_over_time', cols: 'col-lg-8',
            locals: { incomplete_by_week: :@incomplete_reset_by_week, incomplete_by_month: :@incomplete_reset_by_month,
                      completed_by_week: :@completed_reset_by_week, completed_by_month: :@completed_reset_by_month } }
        ]
      },
      {
        id: :check_ins,
        label: 'Check-ins',
        icon: 'bi-clipboard-check',
        cards: [
          { partial: 'dashboard/manager/check_in_totals', cols: 'col-lg-6' },
          { partial: 'dashboard/manager/check_ins_by_timeframe', cols: 'col-lg-6' },
          { partial: 'dashboard/manager/active_users', cols: 'col-lg-6' },
          { partial: 'dashboard/manager/check_ins_over_time', cols: 'col-12',
            locals: { by_day: :@check_ins_over_time } }
        ]
      }
    ]
  end
  # rubocop:enable Metrics/MethodLength
end
# rubocop:enable Metrics/ModuleLength
