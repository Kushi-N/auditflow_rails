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

ActiveRecord::Schema[8.1].define(version: 2026_12_18_000000) do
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

  create_table "audit_assignments", force: :cascade do |t|
    t.bigint "audit_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["audit_id", "user_id"], name: "index_audit_assignments_on_audit_id_and_user_id", unique: true
    t.index ["audit_id"], name: "index_audit_assignments_on_audit_id"
    t.index ["user_id"], name: "index_audit_assignments_on_user_id"
  end

  create_table "audit_responses", force: :cascade do |t|
    t.bigint "audit_id", null: false
    t.bigint "checklist_item_id", null: false
    t.bigint "answered_by_id", null: false
    t.string "answer", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["answered_by_id"], name: "index_audit_responses_on_answered_by_id"
    t.index ["audit_id", "checklist_item_id"], name: "index_audit_responses_on_audit_id_and_checklist_item_id", unique: true
    t.index ["audit_id"], name: "index_audit_responses_on_audit_id"
    t.index ["checklist_item_id"], name: "index_audit_responses_on_checklist_item_id"
  end

  create_table "audits", force: :cascade do |t|
    t.string "title", null: false
    t.text "scope"
    t.bigint "checklist_id", null: false
    t.bigint "created_by_id", null: false
    t.bigint "auditee_id", null: false
    t.bigint "reviewer_id", null: false
    t.datetime "scheduled_at", null: false
    t.datetime "completed_at"
    t.string "status", default: "scheduled", null: false
    t.text "review_note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["auditee_id"], name: "index_audits_on_auditee_id"
    t.index ["checklist_id"], name: "index_audits_on_checklist_id"
    t.index ["created_by_id"], name: "index_audits_on_created_by_id"
    t.index ["reviewer_id"], name: "index_audits_on_reviewer_id"
  end

  create_table "checklist_items", force: :cascade do |t|
    t.bigint "checklist_id", null: false
    t.string "question", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["checklist_id"], name: "index_checklist_items_on_checklist_id"
  end

  create_table "checklists", force: :cascade do |t|
    t.string "title", null: false
    t.text "description"
    t.bigint "created_by_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_by_id"], name: "index_checklists_on_created_by_id"
  end

  create_table "findings", force: :cascade do |t|
    t.bigint "audit_id", null: false
    t.bigint "created_by_id", null: false
    t.string "title", null: false
    t.text "description", null: false
    t.string "severity", default: "medium", null: false
    t.string "status", default: "open", null: false
    t.text "corrective_action"
    t.datetime "resolved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["audit_id"], name: "index_findings_on_audit_id"
    t.index ["created_by_id"], name: "index_findings_on_created_by_id"
  end

  create_table "schedule_changes", force: :cascade do |t|
    t.bigint "audit_id", null: false
    t.bigint "changed_by_id", null: false
    t.datetime "old_at", null: false
    t.datetime "new_at", null: false
    t.text "reason", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["audit_id"], name: "index_schedule_changes_on_audit_id"
    t.index ["changed_by_id"], name: "index_schedule_changes_on_changed_by_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "auditor", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "audit_assignments", "audits"
  add_foreign_key "audit_assignments", "users"
  add_foreign_key "audit_responses", "audits"
  add_foreign_key "audit_responses", "checklist_items"
  add_foreign_key "audit_responses", "users", column: "answered_by_id"
  add_foreign_key "audits", "checklists"
  add_foreign_key "audits", "users", column: "auditee_id"
  add_foreign_key "audits", "users", column: "created_by_id"
  add_foreign_key "audits", "users", column: "reviewer_id"
  add_foreign_key "checklist_items", "checklists"
  add_foreign_key "checklists", "users", column: "created_by_id"
  add_foreign_key "findings", "audits"
  add_foreign_key "findings", "users", column: "created_by_id"
  add_foreign_key "schedule_changes", "audits"
  add_foreign_key "schedule_changes", "users", column: "changed_by_id"
end
