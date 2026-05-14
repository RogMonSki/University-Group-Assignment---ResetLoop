# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Check In' do
  describe 'check in button on customer dashboard', :js do
    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer, :tutorial_completed) }

      before do
        login_as(customer, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the check in button' do
        expect(page).to have_button('Check In')
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager, :tutorial_completed) }

      before do
        login_as(manager, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the check in button' do
        expect(page).to have_button('Check In')
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin, :tutorial_completed) }

      before do
        login_as(admin, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the check in button' do
        expect(page).to have_button('Check In')
      end
    end
  end

  describe 'check in overlay', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    before do
      login_as(customer, scope: :user)
      visit dashboard_customer_path
    end

    it 'is hidden by default' do
      expect(page).not_to have_css('.check-in-overlay.active')
    end

    it 'opens when the check in button is clicked' do
      click_button 'Check In'
      expect(page).to have_css('.check-in-overlay.active')
    end

    it 'displays all four check in type options' do
      click_button 'Check In'
      within('.check-in-overlay') do
        expect(page).to have_button('Text')
        expect(page).to have_button('Photo')
        expect(page).to have_button('Video')
        expect(page).to have_button('Voice Note')
      end
    end

    it 'closes when the close button is clicked' do
      click_button 'Check In'
      expect(page).to have_css('.check-in-overlay.active')

      within('.check-in-overlay') do
        find('#check-in-close').click
      end
      expect(page).not_to have_css('.check-in-overlay.active')
    end

    it 'closes when clicking the overlay background' do
      click_button 'Check In'
      expect(page).to have_css('.check-in-overlay.active')

      page.execute_script("document.querySelector('[data-testid=\"check-in-overlay-backdrop\"]').click()")
      expect(page).not_to have_css('.check-in-overlay.active')
    end
  end

  describe 'check in form types', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    before do
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
    end

    describe 'text check in' do
      it 'shows the text form by default' do
        expect(page).to have_css('#check-in-form-text:not(.d-none)')
      end

      it 'has the text type button active by default' do
        within('.check-in-overlay') do
          text_btn = find('.check-in-type-btn[data-type="text"]')
          expect(text_btn[:class]).to include('active')
        end
      end

      it 'displays a text area for typing a check in' do
        expect(page).to have_css('textarea#check-in-text')
      end
    end

    describe 'photo check in' do
      before do
        within('.check-in-overlay') do
          click_button 'Photo'
        end
      end

      it 'shows the photo upload form' do
        expect(page).to have_css('#check-in-form-photo:not(.d-none)')
      end

      it 'hides the text form' do
        expect(page).to have_css('#check-in-form-text.d-none', visible: false)
      end

      it 'has the photo type button active' do
        within('.check-in-overlay') do
          photo_btn = find('.check-in-type-btn[data-type="photo"]')
          expect(photo_btn[:class]).to include('active')
        end
      end

      it 'has a file input for photos' do
        expect(page).to have_css('input#photo-input[type="file"][accept="image/*"]', visible: :hidden)
      end
    end

    describe 'video check in' do
      before do
        within('.check-in-overlay') do
          click_button 'Video'
        end
      end

      it 'shows the video upload form' do
        expect(page).to have_css('#check-in-form-video:not(.d-none)')
      end

      it 'hides the text form' do
        expect(page).to have_css('#check-in-form-text.d-none', visible: false)
      end

      it 'has the video type button active' do
        within('.check-in-overlay') do
          video_btn = find('.check-in-type-btn[data-type="video"]')
          expect(video_btn[:class]).to include('active')
        end
      end

      it 'has a file input for videos' do
        expect(page).to have_css('input#video-input[type="file"]', visible: :hidden)
      end
    end

    describe 'voice note check in' do
      before do
        within('.check-in-overlay') do
          click_button 'Voice Note'
        end
      end

      it 'shows the voice note form' do
        expect(page).to have_css('#check-in-form-voice:not(.d-none)')
      end

      it 'hides the text form' do
        expect(page).to have_css('#check-in-form-text.d-none', visible: false)
      end

      it 'has the voice note type button active' do
        within('.check-in-overlay') do
          voice_btn = find('.check-in-type-btn[data-type="voice"]')
          expect(voice_btn[:class]).to include('active')
        end
      end

      it 'displays the record button' do
        expect(page).to have_css('#voice-record-btn')
      end
    end

    describe 'switching between types' do
      it 'switches from text to photo and back' do
        within('.check-in-overlay') do
          click_button 'Photo'
          expect(page).to have_css('#check-in-form-photo:not(.d-none)')
          expect(page).to have_css('#check-in-form-text.d-none', visible: false)

          click_button 'Text'
          expect(page).to have_css('#check-in-form-text:not(.d-none)')
          expect(page).to have_css('#check-in-form-photo.d-none', visible: false)
        end
      end

      it 'only shows one form at a time when switching types' do
        within('.check-in-overlay') do
          click_button 'Video'
          visible_forms = all('.check-in-form:not(.d-none)')
          expect(visible_forms.length).to eq(1)

          click_button 'Voice Note'
          visible_forms = all('.check-in-form:not(.d-none)')
          expect(visible_forms.length).to eq(1)
        end
      end

      it 'only has one active type button at a time' do
        within('.check-in-overlay') do
          click_button 'Photo'
          active_buttons = all('.check-in-type-btn.active')
          expect(active_buttons.length).to eq(1)

          click_button 'Voice Note'
          active_buttons = all('.check-in-type-btn.active')
          expect(active_buttons.length).to eq(1)
        end
      end
    end
  end

  describe 'video check-in file handling', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    # The minimal test MP4 lacks codec data so headless Chrome cannot fire
    # loadedmetadata natively.  After attaching the file (which passes the
    # JS MIME-type / size checks), we simulate the event so the preview UI
    # is revealed — exactly as it would be with a real video.
    def attach_video_and_trigger_metadata
      attach_file('video-input', Rails.root.join('spec/factories/files/sample_video.mp4'), make_visible: true)
      page.execute_script(<<~JS)
        var vp = document.getElementById('video-preview');
        Object.defineProperty(vp, 'duration', { get: function() { return 10; }, configurable: true });
        vp.dispatchEvent(new Event('loadedmetadata'));
      JS
    end

    before do
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
      within('.check-in-overlay') do
        click_button 'Video'
      end
    end

    it 'shows an error when an invalid file type is selected' do
      attach_file('video-input', Rails.root.join('spec/factories/files/invalid_file.txt'), make_visible: true)
      expect(page).to have_css('#video-validation-error:not(.d-none)')
      expect(page).to have_content('Please select an MP4, MOV, AVI, or WebM video file')
    end

    it 'does not show preview area for invalid files' do
      attach_file('video-input', Rails.root.join('spec/factories/files/invalid_file.txt'), make_visible: true)
      expect(page).to have_css('#video-preview-area.d-none', visible: false)
    end

    it 'shows the video preview area after selecting a valid video' do
      attach_video_and_trigger_metadata
      expect(page).to have_css('#video-preview-area:not(.d-none)', wait: 5)
    end

    it 'shows the caption input after selecting a valid video' do
      attach_video_and_trigger_metadata
      expect(page).to have_css('#video-caption-area:not(.d-none)', wait: 5)
    end

    it 'shows the submit button after selecting a valid video' do
      attach_video_and_trigger_metadata
      expect(page).to have_css('#video-submit-area:not(.d-none)', wait: 5)
    end

    it 'hides the upload area after selecting a valid video' do
      attach_video_and_trigger_metadata
      expect(page).to have_css('#video-upload-area.d-none', visible: false, wait: 5)
    end

    it 'displays file info after selecting a valid video' do
      attach_video_and_trigger_metadata
      expect(page).to have_css('#video-file-info', text: 'sample_video.mp4', wait: 5)
    end

    it 'shows the Choose Different Video button' do
      attach_video_and_trigger_metadata
      expect(page).to have_button('Choose Different Video', wait: 5)
    end
  end

  describe 'video check-in submission', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    def attach_video_and_trigger_metadata
      attach_file('video-input', Rails.root.join('spec/factories/files/sample_video.mp4'), make_visible: true)
      page.execute_script(<<~JS)
        var vp = document.getElementById('video-preview');
        Object.defineProperty(vp, 'duration', { get: function() { return 10; }, configurable: true });
        vp.dispatchEvent(new Event('loadedmetadata'));
      JS
    end

    # In test env CSRF protection is disabled, so Rails may omit the meta tag.
    # The JS submit handler reads it, so we inject one to prevent a TypeError.
    def ensure_csrf_meta_tag
      page.execute_script(<<~JS)
        if (!document.querySelector('[name="csrf-token"]')) {
          var meta = document.createElement('meta');
          meta.name = 'csrf-token';
          meta.content = 'test-token';
          document.head.appendChild(meta);
        }
      JS
    end

    before do
      create(:charter, :solo, user: customer)
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
      within('.check-in-overlay') do
        click_button 'Video'
      end
      attach_video_and_trigger_metadata
      find('#video-submit-area:not(.d-none)', wait: 5)
      ensure_csrf_meta_tag
      fill_in 'video-title', with: 'My video check-in'
    end

    it 'allows entering a caption' do
      fill_in 'video-caption', with: 'My test caption'
      expect(find('#video-caption').value).to eq('My test caption')
    end

    it 'submits a video check-in and shows success message' do
      fill_in 'video-caption', with: 'Test submission'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#video-success-message:not(.d-none)', wait: 10)
      expect(page).to have_content(/video check-in submitted/i)
    end

    it 'creates a check-in record in the database' do
      fill_in 'video-caption', with: 'Database test'
      expect do
        click_button 'Submit Check-In'
        expect(page).to have_css('#check-in-confirm-modal.show')
        click_button 'Confirm'
        expect(page).to have_css('#video-success-message:not(.d-none)', wait: 10)
      end.to change(CheckIn, :count).by(1)
    end

    it 'shows a confirmation modal before submitting' do
      fill_in 'video-caption', with: 'Test confirmation'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      expect(page).to have_content('Check-ins cannot be edited after submission')
    end

    it 'does not create a check-in when Cancel is clicked' do
      fill_in 'video-caption', with: 'Should not submit'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Cancel'
      expect(page).not_to have_css('#check-in-confirm-modal.show')
      expect(CheckIn.count).to eq(0)
    end
  end

  describe 'check-in feed on dashboard', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    context 'when there are no check-ins' do
      before do
        login_as(customer, scope: :user)
        visit dashboard_customer_path
      end

      it 'does not display the check-in feed section' do
        expect(page).not_to have_css('#check-in-feed')
      end

      it 'does not display the Your Check-Ins heading' do
        expect(page).not_to have_content('Your Check-Ins')
      end
    end

    context 'when check-ins exist' do
      let!(:video_check_in) do
        create(:check_in, :with_video, user: customer, check_in_type: :video, caption: 'My video update')
      end

      before do
        create(:check_in, user: customer, check_in_type: :text, caption: 'My text update')
        login_as(customer, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the Your Check-Ins heading' do
        expect(page).to have_content('Your Check-Ins')
      end

      it 'displays the check-in feed' do
        expect(page).to have_css('#check-in-feed')
      end

      it 'displays check-in captions' do
        expect(page).to have_content('My video update')
        expect(page).to have_content('My text update')
      end

      it 'displays type badges for check-ins' do
        within('#check-in-feed') do
          expect(page).to have_content('Video')
          expect(page).to have_content('Text')
        end
      end

      it 'displays a video player for video check-ins' do
        within('#check-in-feed') do
          expect(page).to have_css('video')
        end
      end

      it 'displays timestamps for check-ins' do
        within('#check-in-feed') do
          expect(page).to have_content(video_check_in.created_at.year.to_s)
        end
      end
    end

    context 'when check-ins belong to another user' do
      let(:other_user) { create(:user, :customer, :tutorial_completed) }

      before do
        create(:check_in, user: other_user, check_in_type: :text, caption: 'Not my check-in')
        login_as(customer, scope: :user)
        visit dashboard_customer_path
      end

      it 'does not display other users check-ins' do
        expect(page).not_to have_content('Not my check-in')
      end
    end
  end

  describe 'text check-in submission', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    def ensure_csrf_meta_tag
      page.execute_script(<<~JS)
        if (!document.querySelector('[name="csrf-token"]')) {
          var meta = document.createElement('meta');
          meta.name = 'csrf-token';
          meta.content = 'test-token';
          document.head.appendChild(meta);
        }
      JS
    end

    before do
      create(:charter, :solo, user: customer)
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
      ensure_csrf_meta_tag
    end

    it 'submits successfully with only a title and no text body' do
      fill_in 'text-title', with: 'Quick update'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#text-success-message:not(.d-none)', wait: 10)
    end

    it 'submits a text check-in and shows success message' do
      fill_in 'text-title', with: 'Run update'
      fill_in 'check-in-text', with: 'ran 5k feeling good'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#text-success-message:not(.d-none)', wait: 10)
      expect(page).to have_content(/check-in submitted/i)
    end

    it 'creates a check-in record in the database' do
      fill_in 'text-title', with: 'Run update'
      fill_in 'check-in-text', with: 'ran 5k feeling good'
      expect do
        click_button 'Submit Check-In'
        expect(page).to have_css('#check-in-confirm-modal.show')
        click_button 'Confirm'
        expect(page).to have_css('#text-success-message:not(.d-none)', wait: 10)
      end.to change(CheckIn, :count).by(1)
    end

    it 'saves the correct check-in type' do
      fill_in 'text-title', with: 'Run update'
      fill_in 'check-in-text', with: 'ran 5k feeling good'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#text-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Run update')
      expect(check_in.check_in_type).to eq('text')
    end

    it 'saves the caption text correctly' do
      fill_in 'text-title', with: 'Run update'
      fill_in 'check-in-text', with: 'ran 5k feeling good'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#text-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Run update')
      expect(check_in.caption).to eq('ran 5k feeling good')
    end

    it 'does not attach media for a text check-in' do
      fill_in 'text-title', with: 'Run update'
      fill_in 'check-in-text', with: 'ran 5k feeling good'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#text-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Run update')
      expect(check_in.media).not_to be_attached
    end

    it 'shows a confirmation modal before submitting' do
      fill_in 'text-title', with: 'Test confirmation'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      expect(page).to have_content('Check-ins cannot be edited after submission')
    end

    it 'does not create a check-in when Cancel is clicked' do
      fill_in 'text-title', with: 'Should not submit'
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Cancel'
      expect(page).not_to have_css('#check-in-confirm-modal.show', wait: 5)
      expect(CheckIn.count).to eq(0)
    end
  end

  describe 'voice note check-in submission', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }
    let(:audio_file) { Rails.root.join('spec/factories/files/sample_audio.webm') }

    before do
      create(:charter, :solo, user: customer)
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
      within('.check-in-overlay') do
        click_button 'Voice Note'
      end
    end

    it 'does not show the submit button before recording' do
      expect(page).not_to have_button('Submit Check-In', visible: true)
    end

    it 'hides the voice preview area by default' do
      expect(page).to have_css('#voice-preview-area.d-none', visible: false)
    end

    it 'shows the file upload option' do
      expect(page).to have_css('#voice-file-upload')
    end

    it 'submits a voice check-in via file upload and shows success message' do
      fill_in 'voice-title', with: 'Voice test title'
      page.execute_script(<<~JS)
        var input = document.getElementById('voice-input');
        var dt = new DataTransfer();
        var blob = new Blob(['fake audio'], { type: 'audio/webm' });
        dt.items.add(new File([blob], 'test.webm', { type: 'audio/webm' }));
        input.files = dt.files;
        input.dispatchEvent(new Event('change', { bubbles: true }));
      JS
      expect(page).to have_css('#voice-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#voice-success-message:not(.d-none)', wait: 10)
      expect(page).to have_content(/voice note submitted/i)
    end

    it 'creates a check-in record in the database' do
      fill_in 'voice-title', with: 'Voice test title'
      page.execute_script(<<~JS)
        var input = document.getElementById('voice-input');
        var dt = new DataTransfer();
        var blob = new Blob(['fake audio'], { type: 'audio/webm' });
        dt.items.add(new File([blob], 'test.webm', { type: 'audio/webm' }));
        input.files = dt.files;
        input.dispatchEvent(new Event('change', { bubbles: true }));
      JS
      expect(page).to have_css('#voice-preview-area:not(.d-none)', wait: 5)
      expect do
        click_button 'Submit Check-In'
        expect(page).to have_css('#check-in-confirm-modal.show')
        click_button 'Confirm'
        expect(page).to have_css('#voice-success-message:not(.d-none)', wait: 10)
      end.to change(CheckIn, :count).by(1)
    end

    it 'saves the correct check-in type' do
      fill_in 'voice-title', with: 'Voice test title'
      page.execute_script(<<~JS)
        var input = document.getElementById('voice-input');
        var dt = new DataTransfer();
        var blob = new Blob(['fake audio'], { type: 'audio/webm' });
        dt.items.add(new File([blob], 'test.webm', { type: 'audio/webm' }));
        input.files = dt.files;
        input.dispatchEvent(new Event('change', { bubbles: true }));
      JS
      expect(page).to have_css('#voice-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#voice-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Voice test title')
      expect(check_in.check_in_type).to eq('voice')
    end

    it 'attaches media for a voice check-in' do
      fill_in 'voice-title', with: 'Voice test title'
      page.execute_script(<<~JS)
        var input = document.getElementById('voice-input');
        var dt = new DataTransfer();
        var blob = new Blob(['fake audio'], { type: 'audio/webm' });
        dt.items.add(new File([blob], 'test.webm', { type: 'audio/webm' }));
        input.files = dt.files;
        input.dispatchEvent(new Event('change', { bubbles: true }));
      JS
      expect(page).to have_css('#voice-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#voice-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Voice test title')
      expect(check_in.media).to be_attached
    end

    it 'shows a confirmation modal before submitting' do
      fill_in 'voice-title', with: 'Voice test title'
      page.execute_script(<<~JS)
        var input = document.getElementById('voice-input');
        var dt = new DataTransfer();
        var blob = new Blob(['fake audio'], { type: 'audio/webm' });
        dt.items.add(new File([blob], 'test.webm', { type: 'audio/webm' }));
        input.files = dt.files;
        input.dispatchEvent(new Event('change', { bubbles: true }));
      JS
      expect(page).to have_css('#voice-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      expect(page).to have_content('Check-ins cannot be edited after submission')
    end

    it 'does not create a check-in when Cancel is clicked' do
      fill_in 'voice-title', with: 'Should not submit'
      page.execute_script(<<~JS)
        var input = document.getElementById('voice-input');
        var dt = new DataTransfer();
        var blob = new Blob(['fake audio'], { type: 'audio/webm' });
        dt.items.add(new File([blob], 'test.webm', { type: 'audio/webm' }));
        input.files = dt.files;
        input.dispatchEvent(new Event('change', { bubbles: true }));
      JS
      expect(page).to have_css('#voice-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Cancel'
      expect(page).not_to have_css('#check-in-confirm-modal.show', wait: 5)
      expect(CheckIn.count).to eq(0)
    end
  end

  describe 'photo camera mode', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    before do
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
      within('.check-in-overlay') do
        click_button 'Photo'
      end
    end

    it 'shows upload and camera mode buttons' do
      within('#check-in-form-photo') do
        expect(page).to have_button('Upload File')
        expect(page).to have_button('Take Photo')
      end
    end

    it 'shows the upload area by default' do
      expect(page).to have_css('#photo-upload-area:not(.d-none)')
      expect(page).to have_css('#photo-camera-area.d-none', visible: false)
    end

    it 'has the Upload File button active by default' do
      within('#check-in-form-photo') do
        upload_btn = find('#photo-mode-upload')
        expect(upload_btn[:class]).to include('active')
      end
    end

    it 'switches to camera area when Take Photo is clicked' do
      within('#check-in-form-photo') do
        click_button 'Take Photo'
      end
      expect(page).to have_css('#photo-camera-area:not(.d-none)')
      expect(page).to have_css('#photo-upload-area.d-none', visible: false)
    end

    it 'switches back to upload area when Upload File is clicked' do
      within('#check-in-form-photo') do
        click_button 'Take Photo'
        click_button 'Upload File'
      end
      expect(page).to have_css('#photo-upload-area:not(.d-none)')
      expect(page).to have_css('#photo-camera-area.d-none', visible: false)
    end

    it 'activates the correct mode button when switching' do
      within('#check-in-form-photo') do
        click_button 'Take Photo'
        expect(find('#photo-mode-camera')[:class]).to include('active')
        expect(find('#photo-mode-upload')[:class]).not_to include('active')

        click_button 'Upload File'
        expect(find('#photo-mode-upload')[:class]).to include('active')
        expect(find('#photo-mode-camera')[:class]).not_to include('active')
      end
    end
  end

  describe 'photo camera capture submission', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }
    let(:image_file) { Rails.root.join('spec/factories/files/test_image.jpg') }

    before do
      create(:charter, :solo, user: customer)
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
      within('.check-in-overlay') do
        click_button 'Photo'
      end
    end

    it 'shows the preview area after file upload' do
      fill_in 'photo-title', with: 'Photo test title'
      attach_file('photo-input', image_file, make_visible: true)
      expect(page).to have_css('#photo-preview-area:not(.d-none)', wait: 5)
    end

    it 'submits a photo check-in and shows success message' do
      fill_in 'photo-title', with: 'Photo test title'
      attach_file('photo-input', image_file, make_visible: true)
      expect(page).to have_css('#photo-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#photo-success-message:not(.d-none)', wait: 10)
      expect(page).to have_content(/photo check-in submitted/i)
    end

    it 'creates a check-in record in the database' do
      fill_in 'photo-title', with: 'Photo test title'
      attach_file('photo-input', image_file, make_visible: true)
      expect(page).to have_css('#photo-preview-area:not(.d-none)', wait: 5)
      expect do
        click_button 'Submit Check-In'
        expect(page).to have_css('#check-in-confirm-modal.show')
        click_button 'Confirm'
        expect(page).to have_css('#photo-success-message:not(.d-none)', wait: 10)
      end.to change(CheckIn, :count).by(1)
    end

    it 'saves the correct check-in type' do
      fill_in 'photo-title', with: 'Photo test title'
      attach_file('photo-input', image_file, make_visible: true)
      expect(page).to have_css('#photo-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#photo-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Photo test title')
      expect(check_in.check_in_type).to eq('photo')
    end

    it 'attaches media for a photo check-in' do
      fill_in 'photo-title', with: 'Photo test title'
      attach_file('photo-input', image_file, make_visible: true)
      expect(page).to have_css('#photo-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#photo-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Photo test title')
      expect(check_in.media).to be_attached
    end

    it 'shows a confirmation modal before submitting' do
      fill_in 'photo-title', with: 'Photo test title'
      attach_file('photo-input', image_file, make_visible: true)
      expect(page).to have_css('#photo-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      expect(page).to have_content('Check-ins cannot be edited after submission')
    end

    it 'does not create a check-in when Cancel is clicked' do
      fill_in 'photo-title', with: 'Should not submit'
      attach_file('photo-input', image_file, make_visible: true)
      expect(page).to have_css('#photo-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Cancel'
      expect(page).not_to have_css('#check-in-confirm-modal.show', wait: 5)
      expect(CheckIn.count).to eq(0)
    end
  end

  describe 'video camera mode', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }

    before do
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
      within('.check-in-overlay') do
        click_button 'Video'
      end
    end

    it 'shows upload and camera mode buttons' do
      within('#check-in-form-video') do
        expect(page).to have_button('Upload File')
        expect(page).to have_button('Record Video')
      end
    end

    it 'shows the upload area by default' do
      expect(page).to have_css('#video-upload-area:not(.d-none)')
      expect(page).to have_css('#video-camera-area.d-none', visible: false)
    end

    it 'has the Upload File button active by default' do
      within('#check-in-form-video') do
        upload_btn = find('#video-mode-upload')
        expect(upload_btn[:class]).to include('active')
      end
    end

    it 'switches to camera area when Record Video is clicked' do
      within('#check-in-form-video') do
        click_button 'Record Video'
      end
      expect(page).to have_css('#video-camera-area:not(.d-none)')
      expect(page).to have_css('#video-upload-area.d-none', visible: false)
    end

    it 'switches back to upload area when Upload File is clicked' do
      within('#check-in-form-video') do
        click_button 'Record Video'
        click_button 'Upload File'
      end
      expect(page).to have_css('#video-upload-area:not(.d-none)')
      expect(page).to have_css('#video-camera-area.d-none', visible: false)
    end

    it 'activates the correct mode button when switching' do
      within('#check-in-form-video') do
        click_button 'Record Video'
        expect(find('#video-mode-camera')[:class]).to include('active')
        expect(find('#video-mode-upload')[:class]).not_to include('active')

        click_button 'Upload File'
        expect(find('#video-mode-upload')[:class]).to include('active')
        expect(find('#video-mode-camera')[:class]).not_to include('active')
      end
    end
  end

  describe 'video camera recording submission', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }
    let(:video_file) { Rails.root.join('spec/factories/files/sample_video.mp4') }

    before do
      create(:charter, :solo, user: customer)
      login_as(customer, scope: :user)
      visit dashboard_customer_path
      click_button 'Check In'
      within('.check-in-overlay') do
        click_button 'Video'
      end
    end

    it 'shows the preview area after file upload' do
      fill_in 'video-title', with: 'Camera video title'
      attach_file('video-input', video_file, make_visible: true)
      expect(page).to have_css('#video-preview-area:not(.d-none)', wait: 5)
    end

    it 'submits a camera video check-in and shows success message' do
      fill_in 'video-title', with: 'Camera video title'
      attach_file('video-input', video_file, make_visible: true)
      expect(page).to have_css('#video-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#video-success-message:not(.d-none)', wait: 10)
      expect(page).to have_content(/video check-in submitted/i)
    end

    it 'creates a check-in record in the database' do
      fill_in 'video-title', with: 'Camera video title'
      attach_file('video-input', video_file, make_visible: true)
      expect(page).to have_css('#video-preview-area:not(.d-none)', wait: 5)
      expect do
        click_button 'Submit Check-In'
        expect(page).to have_css('#check-in-confirm-modal.show')
        click_button 'Confirm'
        expect(page).to have_css('#video-success-message:not(.d-none)', wait: 10)
      end.to change(CheckIn, :count).by(1)
    end

    it 'saves the correct check-in type' do
      fill_in 'video-title', with: 'Camera video title'
      attach_file('video-input', video_file, make_visible: true)
      expect(page).to have_css('#video-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#video-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Camera video title')
      expect(check_in.check_in_type).to eq('video')
    end

    it 'attaches media for a camera video check-in' do
      fill_in 'video-title', with: 'Camera video title'
      attach_file('video-input', video_file, make_visible: true)
      expect(page).to have_css('#video-preview-area:not(.d-none)', wait: 5)
      click_button 'Submit Check-In'
      expect(page).to have_css('#check-in-confirm-modal.show')
      click_button 'Confirm'
      expect(page).to have_css('#video-success-message:not(.d-none)', wait: 10)
      check_in = CheckIn.find_by!(title: 'Camera video title')
      expect(check_in.media).to be_attached
    end
  end

  describe 'group check-in feed', :js do
    let(:customer) { create(:user, :customer, :tutorial_completed) }
    let(:member) { create(:user, :customer, :tutorial_completed) }
    let(:group) { create(:group, owner: customer) }
    let(:charter) { create(:charter, group: group, solo: false) }
    let(:goal) { create(:goal, owner: charter) }

    before do
      create(:group_membership, group: group, user: member)
    end

    it 'shows group member check-ins on the group page' do
      check_in = create(:check_in, user: member, check_in_type: :text, title: 'Member update')
      create(:check_in_goal, check_in: check_in, goal: goal)
      login_as(customer, scope: :user)
      visit dashboard_customer_group_path(group)
      expect(page).to have_content('Group Check-Ins')
      expect(page).to have_content('Member update')
    end

    it 'shows the member name alongside their check-in' do
      check_in = create(:check_in, user: member, check_in_type: :text, title: 'Title test')
      create(:check_in_goal, check_in: check_in, goal: goal)
      login_as(customer, scope: :user)
      visit dashboard_customer_group_path(group)
      within('#group-check-in-feed') do
        expect(page).to have_content(member.name)
      end
    end

    it 'shows tagged goals on group check-ins' do
      charter = create(:charter, group: group, solo: false)
      goal = create(:goal, title: 'Group Goal', owner: charter)
      check_in = create(:check_in, user: member, check_in_type: :text, title: 'Goal progress')
      create(:check_in_goal, check_in: check_in, goal: goal)
      login_as(customer, scope: :user)
      visit dashboard_customer_group_path(group)
      expect(page).to have_content('Group Goal')
    end
  end
end
