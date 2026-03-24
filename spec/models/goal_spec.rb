# frozen_string_literal: true

# == Schema Information
#
# Table name: goals
#
#  id          :bigint           not null, primary key
#  description :text
#  owner_type  :string           not null
#  status      :boolean          default(FALSE)
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  owner_id    :bigint           not null
#
# Indexes
#
#  index_goals_on_owner  (owner_type,owner_id)
#
require 'rails_helper'

RSpec.describe Goal do
  pending "add some examples to (or delete) #{__FILE__}"
end
