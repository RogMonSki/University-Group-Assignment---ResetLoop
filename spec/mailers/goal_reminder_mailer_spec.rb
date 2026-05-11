# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GoalReminderMailer do
  describe 'reminder_email' do
    let(:user) { create(:user, name: 'Test User', email: 'test@example.com') }
    let(:charter) { create(:charter, :solo, user: user, name: 'My Charter') }
    # mail is intentionally lazy (let, not let!) so that context-specific
    # before blocks can modify goal data before the mailer is invoked.
    let(:mail) { described_class.reminder_email(user) }

    before do
      create(:goal, owner: charter, title: 'Exercise daily', status: false)
    end

    it_behaves_like 'a mailer with default from address'

    it 'has a dynamic subject based on incomplete goals' do
      expect(mail.subject).to match(/\AYou have \d+ incomplete goals? to work on\z/i)
    end

    it 'renders the body with incomplete goals' do
      goal = Goal.last
      expect(mail.body.encoded).to match(/Hi Test User/)
      expect(mail.body.encoded).to match(/incomplete goals/i)
      expect(mail.body.encoded).to match(goal.title)
      expect(mail.body.encoded).to match(charter.name)
      expect(mail.body.encoded).to match(/check in/i)
    end

    context 'when there are no incomplete goals' do
      before do
        charter.goals.update_all(status: true)
      end

      it 'shows a congratulations subject' do
        expect(mail.subject).to match(/goals.*great/i)
      end

      it 'renders the body with positive message' do
        expect(mail.body.encoded).to match(/no incomplete goals/i)
      end
    end

    context 'when the user has no name' do
      before { user.update!(name: nil) }

      it 'falls back to "there" in the greeting' do
        expect(mail.body.encoded).to match(/Hi there/)
        expect(mail.body.encoded).not_to match(/Hi  /)
      end
    end
  end

  describe 'check_in_reminder' do
    let(:user) { create(:user, name: 'Test User', email: 'test@example.com') }
    let(:mail) { described_class.check_in_reminder(user) }

    it_behaves_like 'a mailer with default from address'

    it 'renders the headers' do
      expect(mail.subject).to match(/check in/i)
      expect(mail.to).to eq(['test@example.com'])
    end

    it 'renders the body' do
      expect(mail.body.encoded).to match(/Hi Test User/)
      expect(mail.body.encoded).to match(/reminder.*check in/i)
    end

    context 'when the user has no name' do
      before { user.update!(name: nil) }

      it 'falls back to "there" in the greeting' do
        expect(mail.body.encoded).to match(/Hi there/)
        expect(mail.body.encoded).not_to match(/Hi  /)
      end
    end
  end
end
