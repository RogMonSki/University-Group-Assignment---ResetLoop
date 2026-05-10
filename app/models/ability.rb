# frozen_string_literal: true

# Defines CanCan user permissions based on role.
class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new

    setup_public_ability
    return unless user.persisted?

    # all signed-in users can access the customer dashboard and account settings
    setup_customer_ability(user)
    can :create, CheckIn
    can :read, CheckIn, user_id: user.id
    can :report, CheckIn

    # managers can access the manager dashboard
    setup_manager_ability(user)

    # admins can access the admin dashboard
    setup_admin_ability(user)
  end

  def setup_public_ability
    can :create, Analytics::FeatureEvent
    can :create, Analytics::PricingInterest
    can :create, Content::Faq
  end

  # rubocop:disable Metrics/MethodLength
  def setup_customer_ability(user)
    can :show, :customer_dashboard
    can :show, :account_settings
    can :show, :plans
    can :show, :checkout
    can :show, :contact_sales
    can :show, :cancel
    can :show, :billing
    can :create, Charter
    can :update, Charter, user_id: user.id
    can :read, Charter, user_id: user.id
    can :remove_member, Core::Group, owner_id: user.id
    can :regenerate_invite, Core::Group, owner_id: user.id
  end
  # rubocop:enable Metrics/MethodLength

  def setup_manager_ability(user)
    can :show, :manager_dashboard if user.manager? || user.admin?
  end

  def setup_admin_ability(user)
    return unless user.admin?

    can :show, :admin_dashboard
    can :manage, User
    can :flag, CheckIn
    can :clear_reports, CheckIn
    can :manage, Charter
    can :manage, Core::Group
    can :manage, Content::Faq
    can :manage, Content::Review
  end
end
