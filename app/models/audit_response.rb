class AuditResponse < ApplicationRecord
  belongs_to :audit
  belongs_to :checklist_item
  belongs_to :answered_by, class_name: "User"
  has_many_attached :documents
  validates :answer, inclusion: {in: %w[yes no na]}
  validates :checklist_item_id, uniqueness: {scope: :audit_id}
  validate :belongs_to_audit_checklist
  def belongs_to_audit_checklist
    errors.add(:checklist_item, "is outside the audit checklist") if audit && checklist_item && checklist_item.checklist_id != audit.checklist_id
  end
end
