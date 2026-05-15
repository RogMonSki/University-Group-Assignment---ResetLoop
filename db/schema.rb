# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_05_14_203413) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "ahoy_events", force: :cascade do |t|
    t.bigint "visit_id"
    t.bigint "user_id"
    t.string "name"
    t.jsonb "properties"
    t.datetime "time"
    t.index ["name", "time"], name: "index_ahoy_events_on_name_and_time"
    t.index ["properties"], name: "index_ahoy_events_on_properties", opclass: :jsonb_path_ops, using: :gin
    t.index ["user_id"], name: "index_ahoy_events_on_user_id"
    t.index ["visit_id"], name: "index_ahoy_events_on_visit_id"
  end

  create_table "ahoy_visits", force: :cascade do |t|
    t.string "visit_token"
    t.string "visitor_token"
    t.bigint "user_id"
    t.string "ip"
    t.text "user_agent"
    t.text "referrer"
    t.string "referring_domain"
    t.text "landing_page"
    t.string "browser"
    t.string "os"
    t.string "device_type"
    t.string "country"
    t.string "region"
    t.string "city"
    t.float "latitude"
    t.float "longitude"
    t.string "utm_source"
    t.string "utm_medium"
    t.string "utm_term"
    t.string "utm_content"
    t.string "utm_campaign"
    t.string "app_version"
    t.string "os_version"
    t.string "platform"
    t.datetime "started_at"
    t.index ["user_id"], name: "index_ahoy_visits_on_user_id"
    t.index ["visit_token"], name: "index_ahoy_visits_on_visit_token", unique: true
    t.index ["visitor_token", "started_at"], name: "index_ahoy_visits_on_visitor_token_and_started_at"
  end

  create_table "charters", force: :cascade do |t|
    t.string "name", null: false
    t.boolean "solo", default: false, null: false
    t.bigint "user_id"
    t.bigint "group_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "reset", default: false, null: false
    t.datetime "completed_at"
    t.index ["completed_at"], name: "index_charters_on_completed_at"
    t.index ["group_id"], name: "index_charters_on_group_id"
    t.index ["user_id"], name: "index_charters_on_user_id"
  end

  create_table "check_in_goals", force: :cascade do |t|
    t.bigint "check_in_id", null: false
    t.bigint "goal_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["check_in_id", "goal_id"], name: "index_check_in_goals_on_check_in_id_and_goal_id", unique: true
    t.index ["check_in_id"], name: "index_check_in_goals_on_check_in_id"
    t.index ["goal_id"], name: "index_check_in_goals_on_goal_id"
  end

  create_table "check_ins", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "check_in_type", default: 0, null: false
    t.text "caption"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "title", default: "", null: false
    t.boolean "flagged_for_deletion", default: false, null: false
    t.integer "reports_count", default: 0, null: false
    t.index ["check_in_type"], name: "index_check_ins_on_check_in_type"
    t.index ["created_at"], name: "index_check_ins_on_created_at"
    t.index ["user_id"], name: "index_check_ins_on_user_id"
  end

  create_table "content_reports", force: :cascade do |t|
    t.bigint "check_in_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["check_in_id", "user_id"], name: "index_content_reports_on_check_in_id_and_user_id", unique: true
    t.index ["check_in_id"], name: "index_content_reports_on_check_in_id"
    t.index ["user_id"], name: "index_content_reports_on_user_id"
  end

  create_table "core_member_focused_goals", force: :cascade do |t|
    t.bigint "group_membership_id", null: false
    t.bigint "goal_id", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["goal_id"], name: "index_core_member_focused_goals_on_goal_id"
    t.index ["group_membership_id", "goal_id"], name: "idx_member_focused_goals_on_membership_and_goal", unique: true
    t.index ["group_membership_id"], name: "index_core_member_focused_goals_on_group_membership_id"
  end

  create_table "delayed_jobs", force: :cascade do |t|
    t.integer "priority", default: 0, null: false
    t.integer "attempts", default: 0, null: false
    t.text "handler", null: false
    t.text "last_error"
    t.datetime "run_at"
    t.datetime "locked_at"
    t.datetime "failed_at"
    t.string "locked_by"
    t.string "queue"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["priority", "run_at"], name: "delayed_jobs_priority"
  end

  create_table "faq", force: :cascade do |t|
    t.string "email", null: false
    t.text "question", null: false
    t.text "answer", default: ""
    t.boolean "visible", default: true
    t.integer "clicks", default: 0
  end

  create_table "feature_events", force: :cascade do |t|
    t.string "feature_name"
    t.string "event_type"
    t.integer "duration"
    t.string "platform"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "geo_visits", force: :cascade do |t|
    t.string "landing_page"
    t.string "country"
    t.string "city"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "goals", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.boolean "status", default: false
    t.string "owner_type", null: false
    t.bigint "owner_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "completed_at"
    t.index ["owner_type", "owner_id"], name: "index_goals_on_owner"
  end

  create_table "group_memberships", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "warnings_count", default: 0, null: false
    t.index ["group_id", "user_id"], name: "index_group_memberships_on_group_id_and_user_id", unique: true
    t.index ["group_id"], name: "index_group_memberships_on_group_id"
    t.index ["user_id"], name: "index_group_memberships_on_user_id"
  end

  create_table "groups", force: :cascade do |t|
    t.string "name", null: false
    t.bigint "owner_id", null: false
    t.integer "user_count", default: 1, null: false
    t.string "invite_token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "leader_warnings_count", default: 0, null: false
    t.index ["invite_token"], name: "index_groups_on_invite_token", unique: true
    t.index ["owner_id"], name: "index_groups_on_owner_id"
  end

  create_table "interests", force: :cascade do |t|
    t.string "username"
    t.string "email"
    t.string "phone"
    t.text "details"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "ip_address"
  end

  create_table "page_visits", force: :cascade do |t|
    t.string "page_url"
    t.string "ip_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
  end

  create_table "pricing_interests", force: :cascade do |t|
    t.string "plan"
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_pricing_interests_on_created_at"
    t.index ["plan"], name: "index_pricing_interests_on_plan"
  end

  create_table "registrations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "referrer"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_registrations_on_user_id"
  end

  create_table "reviews", force: :cascade do |t|
    t.text "review_title", default: "", null: false
    t.text "review", default: "", null: false
    t.integer "rating", default: 0, null: false
    t.integer "views", default: 0, null: false
    t.boolean "visibility", default: false, null: false
    t.bigint "user_id", null: false
    t.integer "priority", default: 0, null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.string "session_id", null: false
    t.text "data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id"], name: "index_sessions_on_session_id", unique: true
    t.index ["updated_at"], name: "index_sessions_on_updated_at"
  end

  create_table "user", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "role", null: false
    t.string "encrypted_password", default: ""
    t.string "registered_interest", default: "f"
  end

  create_table "user_subscriptions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "started_at", null: false
    t.datetime "expires_at", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "plan_name", default: 0, null: false
    t.index ["user_id"], name: "index_user_subscriptions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.integer "role", default: 0, null: false
    t.bigint "ahoy_visit_id"
    t.string "name"
    t.bigint "user_subscriptions_id"
    t.boolean "banned"
    t.time "reminder_time", default: "2000-01-01 09:00:00"
    t.text "reminder_days"
    t.text "charter_reminder_days"
    t.time "charter_reminder_time", default: "2000-01-01 09:00:00"
    t.boolean "reset_flag", default: false
    t.datetime "reset_reminder_sent_at"
    t.datetime "tutorial_completed_at"
    t.boolean "tutorial_seen", default: false, null: false
    t.index ["ahoy_visit_id"], name: "index_users_on_ahoy_visit_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_flag", "reset_reminder_sent_at"], name: "index_users_on_reset_flag_and_sent_at"
    t.index ["reset_flag"], name: "index_users_on_reset_flag_true", where: "(reset_flag = true)"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["user_subscriptions_id"], name: "index_users_on_user_subscriptions_id"
  end

  add_foreign_key "charters", "groups"
  add_foreign_key "charters", "users"
  add_foreign_key "check_in_goals", "check_ins"
  add_foreign_key "check_in_goals", "goals"
  add_foreign_key "check_ins", "users"
  add_foreign_key "content_reports", "check_ins"
  add_foreign_key "content_reports", "users"
  add_foreign_key "core_member_focused_goals", "goals"
  add_foreign_key "core_member_focused_goals", "group_memberships"
  add_foreign_key "group_memberships", "groups"
  add_foreign_key "group_memberships", "users"
  add_foreign_key "groups", "users", column: "owner_id"
  add_foreign_key "reviews", "users"
  add_foreign_key "user_subscriptions", "users"
  add_foreign_key "users", "ahoy_visits"
  add_foreign_key "users", "user_subscriptions", column: "user_subscriptions_id"
end
