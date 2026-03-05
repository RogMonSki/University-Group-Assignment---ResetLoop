# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Check In' do
  describe 'check in button on customer dashboard', :js do
    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before do
        login_as(customer, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the check in button' do
        expect(page).to have_button('Check In')
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before do
        login_as(manager, scope: :user)
        visit dashboard_customer_path
      end

      it 'displays the check in button' do
        expect(page).to have_button('Check In')
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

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
    let(:customer) { create(:user, :customer) }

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

    it 'displays the check in header' do
      click_button 'Check In'
      within('.check-in-overlay') do
        expect(page).to have_content('Check In')
      end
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

      find('#check-in-overlay').click(x: -500, y: 0)
      expect(page).not_to have_css('.check-in-overlay.active')
    end
  end

  describe 'check in form types', :js do
    let(:customer) { create(:user, :customer) }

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

      it 'displays the text form label' do
        within('#check-in-form-text') do
          expect(page).to have_content("What's on your mind?")
        end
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

      it 'displays the photo upload area' do
        within('#check-in-form-photo') do
          expect(page).to have_content('Drag and drop your photo here')
          expect(page).to have_content('Supports JPG, PNG, GIF')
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

      it 'displays the video upload area' do
        within('#check-in-form-video') do
          expect(page).to have_content('Drag and drop your video here')
          expect(page).to have_content('Supports MP4, MOV, AVI')
        end
      end

      it 'has a file input for videos' do
        expect(page).to have_css('input#video-input[type="file"][accept="video/*"]', visible: :hidden)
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

      it 'displays recording instructions' do
        within('#check-in-form-voice') do
          expect(page).to have_content('Hold the button below to record your voice note')
          expect(page).to have_content('Press and hold to record')
        end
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
end
