# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    # All users (including guests) have no permissions by default
    return unless user.present?

    # All signed-in users can access the customer dashboard
    can :show, :customer_dashboard

    # Managers can access the manager dashboard
    if user.manager? || user.admin?
      can :show, :manager_dashboard
    end

    # Admins can access the admin dashboard
    if user.admin?
      can :show, :admin_dashboard
      can :manage, User
    end
  end
end
