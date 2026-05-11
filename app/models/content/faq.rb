# frozen_string_literal: true

# == Schema Information
#
# Table name: faq
#
#  id       :bigint           not null, primary key
#  answer   :text             default("")
#  clicks   :integer          default(0)
#  email    :string           not null
#  question :text             not null
#  visible  :boolean          default(TRUE)
#
module Content
  # Represents a frequently asked question entry with answer and visibility.
  class Faq < ApplicationRecord
    self.table_name = 'faq' # explicitly use singular table name

    validates :question, :email, presence: true

    scope :visible, -> { where(visible: true) }
    scope :hidden, -> { where(visible: false) }
  end
end
