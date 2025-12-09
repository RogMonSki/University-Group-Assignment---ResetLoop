# == Schema Information
#
# Table name: page_visits
#
#  id         :bigint           not null, primary key
#  ip_address :string
#  page_url   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#
class PageVisit < ApplicationRecord
    belongs_to :user, optional: true
    def self.analytics
        self.where('created_at >= ?', 1.weeks.ago)
            .group("DATE(created_at)")
            .count
            .sort
            .to_h
            .transform_keys{ |date| date.strftime('%y-%m-%d') }
    end
end
