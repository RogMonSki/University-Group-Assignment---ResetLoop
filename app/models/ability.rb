# frozen_string_literal: true

# Defines CanCan user permissions based on role.
class Ability
  include CanCan::Ability

  def initialize(user)
    # all users (including guests) have no permissions by default
    return if user.blank?

    # all signed-in users can access the customer dashboard and account settings
    setup_customer_ability(user)
    can :create, CheckIn
    can :read, CheckIn, user_id: user.id

    # managers can access the manager dashboard
    setup_manager_ability(user)

    # admins can access the admin dashboard
    setup_admin_ability(user)
  end

  def setup_customer_ability(_user)
    can :show, :customer_dashboard
    can :show, :account_settings
    can :show, :plans
    can :show, :checkout
    can :show, :contact_sales
    can :show, :cancel
  end

  def setup_manager_ability(user)
    can :show, :manager_dashboard if user.manager? || user.admin?
  end

  def setup_admin_ability(user)
    return unless user.admin?

    can :show, :admin_dashboard
    can :manage, User
    can :flag, CheckIn
    can :manage, Charter
    can :manage, Core::Group
  end
end
