# frozen_string_literal: true

# Defines CanCan user permissions based on role.
class Ability
  include CanCan::Ability

  def initialize(user)
    # All users (including guests) have no permissions by default
    return if user.blank?

    # All signed-in users can access the customer dashboard and account settings
    can :show, :customer_dashboard
    can :show, :account_settings
    can :show, :plans
    can :show, :checkout
    can :show, :contact_sales
    can :show, :cancel

    # Managers can access the manager dashboard
    can :show, :manager_dashboard if user.manager? || user.admin?

    # Admins can access the admin dashboard
    return unless user.admin?

    can :show, :admin_dashboard
    can :manage, User
  end
end
