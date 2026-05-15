# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DashboardHelper do
  let(:admin_controller) { instance_double(Dashboard::Admin::AdminController) }
  let(:manager_controller) { instance_double(Dashboard::Manager::ManagerController) }
  let(:other_controller) { instance_double(Dashboard::Customer::CustomerController) }

  describe '#admin_dashboard?' do
    it 'returns true for admin controller' do
      allow(helper).to receive(:controller).and_return(admin_controller)
      allow(admin_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(true)
      expect(helper.admin_dashboard?).to be true
    end

    it 'returns false for manager controller' do
      allow(helper).to receive(:controller).and_return(manager_controller)
      allow(manager_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(false)
      expect(helper.admin_dashboard?).to be false
    end
  end

  describe '#manager_dashboard?' do
    it 'returns true for manager controller' do
      allow(helper).to receive(:controller).and_return(manager_controller)
      allow(manager_controller).to receive(:is_a?).with(Dashboard::Manager::ManagerController).and_return(true)
      expect(helper.manager_dashboard?).to be true
    end

    it 'returns false for admin controller' do
      allow(helper).to receive(:controller).and_return(admin_controller)
      allow(admin_controller).to receive(:is_a?).with(Dashboard::Manager::ManagerController).and_return(false)
      expect(helper.manager_dashboard?).to be false
    end
  end

  describe '#dashboard_title' do
    it 'returns Admin Dashboard title for admin' do
      allow(helper).to receive(:controller).and_return(admin_controller)
      allow(admin_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(true)
      expect(helper.dashboard_title).to eq('Admin Dashboard')
    end

    it 'returns Manager Dashboard title for manager' do
      allow(helper).to receive(:controller).and_return(manager_controller)
      allow(manager_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(false)
      expect(helper.dashboard_title).to eq('Manager Dashboard')
    end
  end

  describe '#dashboard_subtitle' do
    it 'returns admin subtitle for admin' do
      allow(helper).to receive(:controller).and_return(admin_controller)
      allow(admin_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(true)
      expect(helper.dashboard_subtitle).to eq('Manage users, content, and platform operations')
    end

    it 'returns manager subtitle for manager' do
      allow(helper).to receive(:controller).and_return(manager_controller)
      allow(manager_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(false)
      expect(helper.dashboard_subtitle).to eq('Analytics and metrics overview')
    end
  end

  describe '#dashboard_tabs' do
    it 'returns admin tabs for admin controller' do
      allow(helper).to receive(:controller).and_return(admin_controller)
      allow(admin_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(true)
      tabs = helper.dashboard_tabs
      expect(tabs).to be_an(Array)
      expect(tabs.pluck(:id)).to include(:users, :content, :groups)
    end

    it 'returns manager tabs for manager controller' do
      allow(helper).to receive(:controller).and_return(manager_controller)
      allow(manager_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(false)
      tabs = helper.dashboard_tabs
      expect(tabs).to be_an(Array)
      expect(tabs.pluck(:id)).to include(:traffic, :registrations, :groups, :check_ins)
    end

    it 'includes locals for reviews card in admin tabs' do
      allow(helper).to receive(:controller).and_return(admin_controller)
      allow(admin_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(true)
      tabs = helper.dashboard_tabs
      content_tab = tabs.find { |tab| tab[:id] == :content }
      reviews_card = content_tab[:cards].find { |card| card[:partial] == 'dashboard/admin/reviews' }
      expect(reviews_card[:locals]).to eq({ reviews: :@reviews, featured_reviews: :@featured_reviews })
    end

    it 'includes locals for registrations card in admin tabs' do
      allow(helper).to receive(:controller).and_return(admin_controller)
      allow(admin_controller).to receive(:is_a?).with(Dashboard::Admin::AdminController).and_return(true)
      tabs = helper.dashboard_tabs
      registrations_tab = tabs.find { |tab| tab[:id] == :registrations }
      registrations_card = registrations_tab[:cards].first
      expect(registrations_card[:locals]).to eq({ interests: :@interests })
    end
  end

  describe 'ALLOWED_LOCALS' do
    it 'includes @reviews and @featured_reviews' do
      expect(described_class::ALLOWED_LOCALS).to include(:@reviews, :@featured_reviews)
    end

    it 'includes @interests' do
      expect(described_class::ALLOWED_LOCALS).to include(:@interests)
    end
  end

  describe '#resolve_card_locals' do
    before do
      @users = %w[user1 user2]
      @total = 42
    end

    it 'resolves allowed symbol locals to instance variables' do
      card = { locals: { users: :@users } }
      result = helper.resolve_card_locals(card)
      expect(result).to eq({ users: %w[user1 user2] })
    end

    it 'passes through non-symbol values unchanged' do
      card = { locals: { total: 42, label: 'test' } }
      result = helper.resolve_card_locals(card)
      expect(result).to eq({ total: 42, label: 'test' })
    end

    it 'returns empty hash when card has no locals' do
      card = {}
      result = helper.resolve_card_locals(card)
      expect(result).to eq({})
    end

    it 'rejects disallowed instance variable symbols' do
      @secret = 'hidden'
      card = { locals: { data: :@secret } }
      result = helper.resolve_card_locals(card)
      expect(result).to eq({ data: :@secret })
    end
  end
end
