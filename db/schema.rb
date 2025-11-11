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

ActiveRecord::Schema[8.0].define(version: 2025_11_10_000002) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "admins", force: :cascade do |t|
    t.string "email", null: false
    t.string "full_name"
    t.string "uid"
    t.string "avatar_url"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.datetime "last_request_at"
    t.index ["email"], name: "index_admins_on_email", unique: true
  end

  create_table "attendances", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.bigint "user_id", null: false
    t.datetime "checked_in_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_attendances_on_event_id"
    t.index ["user_id", "event_id"], name: "index_attendances_on_user_and_event", unique: true
    t.index ["user_id"], name: "index_attendances_on_user_id"
  end

  create_table "chatroom_memberships", force: :cascade do |t|
    t.bigint "role_id", null: false
    t.bigint "chatroom_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chatroom_id"], name: "index_chatroom_memberships_on_chatroom_id"
    t.index ["role_id"], name: "index_chatroom_memberships_on_role_id"
  end

  create_table "chatrooms", force: :cascade do |t|
    t.string "chatroom_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["id"], name: "index_chatrooms_on_id", unique: true
  end

  create_table "direct_chatroom_memberships", force: :cascade do |t|
    t.bigint "chatroom_id", null: false
    t.bigint "user1_id", null: false
    t.bigint "user2_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chatroom_id"], name: "index_direct_chatroom_memberships_on_chatroom_id"
    t.index ["user1_id"], name: "index_direct_chatroom_memberships_on_user1_id"
    t.index ["user2_id"], name: "index_direct_chatroom_memberships_on_user2_id"
  end

  create_table "events", force: :cascade do |t|
    t.string "event_name"
    t.datetime "created_at", null: false
    t.string "event_location"
    t.text "event_info"
    t.string "event_type"
    t.datetime "event_start"
    t.datetime "event_finish"
    t.string "speaker_name"
    t.integer "event_points"
    t.boolean "is_public", default: false
  end

  create_table "message_flags", force: :cascade do |t|
    t.bigint "message_id", null: false
    t.text "reason", null: false
    t.datetime "flagged_at", null: false
    t.bigint "reviewed_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["message_id"], name: "index_message_flags_on_message_id"
    t.index ["reviewed_by"], name: "index_message_flags_on_reviewed_by"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "chatroom_id", null: false
    t.bigint "user_id", null: false
    t.text "message_context"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chatroom_id"], name: "index_messages_on_chatroom_id"
    t.index ["id"], name: "index_messages_on_id", unique: true
    t.index ["user_id"], name: "index_messages_on_user_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.string "notification_title"
    t.text "notification_content"
    t.bigint "role_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["role_id"], name: "index_notifications_on_role_id"
  end

  create_table "roles", force: :cascade do |t|
    t.string "role_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "user_stats", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "total_attendances"
    t.decimal "total_payments"
    t.decimal "total_donations"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_user_stats_on_user_id"
  end

  create_table "user_timeouts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "timeout_start", null: false
    t.datetime "timeout_end", null: false
    t.bigint "issued_by", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["issued_by"], name: "index_user_timeouts_on_issued_by"
    t.index ["user_id"], name: "index_user_timeouts_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.bigint "role_id", default: 5, null: false
    t.string "first_name"
    t.string "last_name"
    t.string "email"
    t.string "phone_number"
    t.integer "total_points", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "uid"
    t.string "avatar_url"
    t.string "provider"
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role_id"], name: "index_users_on_role_id"
  end

  add_foreign_key "attendances", "events"
  add_foreign_key "attendances", "users"
  add_foreign_key "chatroom_memberships", "chatrooms"
  add_foreign_key "chatroom_memberships", "roles"
  add_foreign_key "direct_chatroom_memberships", "chatrooms"
  add_foreign_key "direct_chatroom_memberships", "users", column: "user1_id"
  add_foreign_key "direct_chatroom_memberships", "users", column: "user2_id"
  add_foreign_key "message_flags", "messages"
  add_foreign_key "message_flags", "users", column: "reviewed_by"
  add_foreign_key "messages", "chatrooms"
  add_foreign_key "messages", "users"
  add_foreign_key "notifications", "roles"
  add_foreign_key "user_stats", "users"
  add_foreign_key "user_timeouts", "users"
  add_foreign_key "user_timeouts", "users", column: "issued_by"
  add_foreign_key "users", "roles"
end
