# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PurgeFlaggedCheckInsJob do
  before do
    freeze_time
    ActiveJob::Base.queue_adapter = :test
    ActiveJob::Base.queue_adapter.enqueued_jobs.clear
  end

  let(:customer) { create(:user, :customer) }

  describe '#perform' do
    context 'when check-in is flagged and grace period has expired' do
      it 'destroys the check-in' do
        check_in = create(:check_in, user: customer)
        check_in.update_columns(flagged_for_deletion: true, updated_at: 25.hours.ago)

        expect do
          described_class.perform_now(check_in.id)
        end.to change(CheckIn, :count).by(-1)

        expect(CheckIn.exists?(check_in.id)).to be false
      end
    end

    context 'when check-in is flagged but grace period has not expired' do
      it 'does not destroy the check-in' do
        check_in = create(:check_in, user: customer)
        check_in.update_columns(flagged_for_deletion: true, updated_at: 23.hours.ago)

        expect do
          described_class.perform_now(check_in.id)
        end.not_to(change(CheckIn, :count))

        expect(check_in.reload).to be_present
      end
    end

    context 'when check-in has been unflagged' do
      it 'does not destroy the check-in' do
        check_in = create(:check_in, user: customer)
        check_in.update_columns(flagged_for_deletion: false, updated_at: 25.hours.ago)

        expect do
          described_class.perform_now(check_in.id)
        end.not_to(change(CheckIn, :count))

        expect(check_in.reload).to be_present
      end
    end

    context 'when check-in no longer exists' do
      it 'does not raise an error' do
        expect do
          described_class.perform_now(999_999)
        end.not_to raise_error
      end
    end

    context 'when check-in is flagged at exactly the grace period boundary' do
      it 'destroys the check-in (uses strict greater-than)' do
        check_in = create(:check_in, user: customer)
        check_in.update_columns(flagged_for_deletion: true, updated_at: 24.hours.ago)

        expect do
          described_class.perform_now(check_in.id)
        end.to change(CheckIn, :count).by(-1)
      end
    end

    context 'when called with nil' do
      it 'does not raise an error' do
        expect do
          described_class.perform_now(nil)
        end.not_to raise_error
      end
    end
  end
end
