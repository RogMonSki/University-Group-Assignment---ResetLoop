# frozen_string_literal: true

# Base controller providing shared functionality for all controllers.
class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

  # Disabling caching will prevent sensitive information being stored in the
  # browser cache. If your app does not deal with sensitive information then it
  # may be worth enabling caching for performance.
  before_action :update_headers_to_disable_caching
  before_action :ensure_ahoy_visit
  # Handle unauthorized access - redirect to login if not signed in, or show access denied
  rescue_from CanCan::AccessDenied do |_exception|
    if user_signed_in?
      redirect_to root_path, alert: 'You are not authorized to access this page.'
    else
      redirect_to new_user_session_path, alert: 'Please sign in to access this page.'
    end
  end

  private

  def update_headers_to_disable_caching
    response.headers['Cache-Control'] = 'no-cache, no-cache="set-cookie", no-store, private, proxy-revalidate'
    response.headers['Pragma'] = 'no-cache'
    response.headers['Expires'] = '-1'
  end

  def after_sign_in(_resource)
    dashboard_path
  end

  def register_page_visit
    PageVisit.create!(
      ip_address: request.remote_ip,
      page_url: request.path
    )
  end

  def ensure_ahoy_visit
    current_visit
  end
end
