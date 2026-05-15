# frozen_string_literal: true

# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)

Rails.logger.debug 'Clearing old data...'
Content::Faq.destroy_all
Content::Review.destroy_all
User.destroy_all
Rails.logger.debug 'Old data cleared.'

# Sample users for each role
Rails.logger.debug 'Creating sample users...'

admin = User.find_or_initialize_by(email: 'admin@example.com')
admin.name = 'admin'
admin.password = 'password12345'
admin.password_confirmation = 'password12345'
admin.role = :admin
admin.save!
Rails.logger.debug { "  Created admin: #{admin.email}" }

manager = User.find_or_initialize_by(email: 'manager@example.com')
manager.name = 'manager'
manager.password = 'password12345'
manager.password_confirmation = 'password12345'
manager.role = :manager
manager.save!
Rails.logger.debug { "  Created manager: #{manager.email}" }

customer = User.find_or_initialize_by(email: 'customer@example.com')
customer.name = 'customer'
customer.password = 'password12345'
customer.password_confirmation = 'password12345'
customer.role = :customer
customer.save!
Rails.logger.debug { "  Created customer: #{customer.email}" }

customer2 = User.find_or_initialize_by(email: 'customer2@example.com')
customer2.name = 'customer2'
customer2.password = 'password12345'
customer2.password_confirmation = 'password12345'
customer2.role = :customer
customer2.save!
Rails.logger.debug { "  Created customer: #{customer2.email}" }

reset_user = User.find_or_initialize_by(email: 'resetuser@example.com')
reset_user.name = 'resetuser'
reset_user.password = 'password12345'
reset_user.password_confirmation = 'password12345'
reset_user.role = :customer
reset_user.reset_flag = true
reset_user.last_sign_in_at = 10.days.ago
reset_user.current_sign_in_at = 10.days.ago
reset_user.save!
Rails.logger.debug { "  Created reset user: #{reset_user.email} (reset_flag: true)" }

original_charter = Charter.find_or_create_by(user: reset_user, solo: true, reset: false) do |charter|
  charter.name = "#{reset_user.name}'s Charter"
end
original_charter.goals.find_or_create_by(title: 'Exercise 3 times a week', description: 'Stay active')
original_charter.goals.find_or_create_by(title: 'Drink 8 glasses of water daily', description: 'Stay hydrated')
Rails.logger.debug { '  Created original charter for reset user' }

charter_user = User.find_or_initialize_by(email: 'charteruser@example.com')
charter_user.name = 'charteruser'
charter_user.password = 'password12345'
charter_user.password_confirmation = 'password12345'
charter_user.role = :customer
charter_user.save!
Rails.logger.debug { "  Created customer: #{charter_user.email}" }

charter_user_charter = Charter.find_or_create_by(user: charter_user, solo: true, reset: false) do |charter|
  charter.name = "#{charter_user.name}'s Charter"
end
charter_user_charter.goals.find_or_create_by(title: 'Morning stretch routine', description: '10 minutes of stretching')
charter_user_charter.goals.find_or_create_by(title: 'Meditate for 5 minutes', description: 'Daily mindfulness practice')
Rails.logger.debug { '  Created charter for charteruser' }

checkin_user = User.find_or_initialize_by(email: 'checkinuser@example.com')
checkin_user.name = 'checkinuser'
checkin_user.password = 'password12345'
checkin_user.password_confirmation = 'password12345'
checkin_user.role = :customer
checkin_user.save!
Rails.logger.debug { "  Created customer: #{checkin_user.email}" }

checkin_user_charter = Charter.find_or_create_by(user: checkin_user, solo: true, reset: false) do |charter|
  charter.name = "#{checkin_user.name}'s Charter"
end
goal_one = checkin_user_charter.goals.find_or_create_by(title: 'Run 3 miles', description: 'Cardio workout')
goal_two = checkin_user_charter.goals.find_or_create_by(title: 'Drink 2L of water', description: 'Daily hydration')
goal_three = checkin_user_charter.goals.find_or_create_by(title: 'Sleep 8 hours', description: 'Rest and recovery')
Rails.logger.debug { '  Created charter for checkinuser' }

5.times do |i|
  check_in = CheckIn.find_or_create_by(user: checkin_user, title: "Check-in #{i + 1}",
                                       created_at: (i + 1).days.ago) do |ci|
    ci.check_in_type = :text
    ci.caption = "Day #{i + 1} progress update"
  end
  goals_to_tag = [goal_one, goal_two, goal_three].sample(rand(1..3))
  goals_to_tag.each do |goal|
    check_in.check_in_goals.find_or_create_by(goal: goal)
  end
end
Rails.logger.debug { '  Created 5 check-ins for checkinuser' }

Rails.logger.debug 'Done! Sample users created with password: password12345'

Rails.logger.debug 'Seeding Reviews...'

titles = ['Amazing Service', 'Not what I expected', 'Highly Recommend', 'Decent quality', 'Will buy again',
          "Won't buy again", 'Good service', 'Bad service', 'Whats the point?', 'Helped me get in shape!']
content = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore.'
name = 'Jone Doe'

10.times do |i|
  review = Content::Review.create!(
    review_title: titles.sample,
    name: name,
    review: content,
    rating: rand(1..5),
    views: 0,
    visibility: true,
    user: customer,
    priority: 0,
    created_at: Time.current - rand(1..100).days
  )

  # make top 3 reviews
  review.update(priority: i) if i + 1 <= 4
end
Rails.logger.debug { "Created #{Content::Review.count} reviews." }

Rails.logger.debug 'Creating sample FAQs...'

faqs = [
  {
    email: 'admin@example.com',
    question: 'How do I get started with ResetLoop?',
    answer: 'Getting started is easy! Simply sign up for a free trial, and you will have access to all features ' \
            'for 14 days. Our onboarding wizard will guide you through setting up your first project in minutes.',
    visible: true,
    clicks: 0
  },
  {
    email: 'admin@example.com',
    question: 'Do I need lots of time to use this?',
    answer: 'No. ResetLoop is designed around small, fast actions and 5-second check-ins.',
    visible: true,
    clicks: 0
  },
  {
    email: 'admin@example.com',
    question: 'What happens if I break my streak?',
    answer: 'The Reset Mechanic helps you acknowledge it, shrink your goals, and build a fresh restart ' \
            'plan instead of starting from scratch.',
    visible: true,
    clicks: 0
  },
  {
    email: 'admin@example.com',
    question: 'Is this just another habit tracker?',
    answer: 'No. It focuses on emotional accountability, social groups, and guilt-free resets.',
    visible: true,
    clicks: 0
  },
  {
    email: 'admin@example.com',
    question: 'Can I use this with my friends and team?',
    answer: 'Yes. The app is built around micro-groups.',
    visible: true,
    clicks: 0
  },
  {
    email: 'admin@example.com',
    question: 'What kind of habits can I track?',
    answer: 'Any health and wellbeing habits such as movement, stretching, sleep, or hydration.',
    visible: true,
    clicks: 0
  },
  {
    email: 'admin@example.com',
    question: 'How does social accountability work?',
    answer: 'You form small groups with a simple charter and share quick check-ins.',
    visible: true,
    clicks: 0
  }
]

faqs.each do |faq_attrs|
  faq = Content::Faq.find_or_initialize_by(question: faq_attrs[:question])
  faq.update!(faq_attrs)
  Rails.logger.debug { "  Created/updated FAQ: #{faq.question}" }
end

Rails.logger.debug 'Done! Sample FAQs created.'
