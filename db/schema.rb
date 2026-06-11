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

ActiveRecord::Schema[8.0].define(version: 2025_06_10_220002) do
  create_table "events", force: :cascade do |t|
    t.string "name", null: false
    t.integer "total_seats", null: false
    t.datetime "event_date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_date"], name: "index_events_on_event_date"
    t.index ["name"], name: "index_events_on_name", unique: true
  end

  create_table "registrations", force: :cascade do |t|
    t.integer "event_id", null: false
    t.string "user_name", null: false
    t.datetime "registered_at", null: false
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id", "user_name"], name: "index_active_registrations_on_event_and_user", unique: true, where: "status = 'active'"
    t.index ["event_id"], name: "index_registrations_on_event_id"
    t.index ["status"], name: "index_registrations_on_status"
  end

  add_foreign_key "registrations", "events"
end
