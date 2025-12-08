class ReportsController < ApplicationController
  before_action :authenticate_user!, only: [:landing_geo]
  before_action :require_manager,    only: [:landing_geo]

  def landing_geo
    landing_event_name = "Landing Page View"

    @stats = Ahoy::Visit
               .joins(:events)
               .where(ahoy_events: { name: landing_event_name })
               .group(:country, :region, :city)
               .order(Arel.sql("count_all DESC"))
               .count
  end

  private

  def require_manager
    unless current_user&.manager?
      redirect_to root_path, alert: 'Access denied.'
    end
  end
end
