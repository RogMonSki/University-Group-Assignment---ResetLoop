# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)

# Sample users for each role
puts "Creating sample users..."

admin = User.find_or_initialize_by(email: 'admin@example.com')
admin.password = 'password123'
admin.password_confirmation = 'password123'
admin.role = :admin
admin.save!
puts "  Created admin: #{admin.email}"

manager = User.find_or_initialize_by(email: 'manager@example.com')
manager.password = 'password123'
manager.password_confirmation = 'password123'
manager.role = :manager
manager.save!
puts "  Created manager: #{manager.email}"

customer = User.find_or_initialize_by(email: 'customer@example.com')
customer.password = 'password123'
customer.password_confirmation = 'password123'
customer.role = :customer
customer.save!
puts "  Created customer: #{customer.email}"

puts "Done! Sample users created with password: password123"
