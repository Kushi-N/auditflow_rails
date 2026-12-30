class AuditAssignment < ApplicationRecord
  belongs_to :audit
  belongs_to :user
  validates :user_id, uniqueness: {scope: :audit_id}
  validate :assigned_auditor
  def assigned_auditor
    errors.add(:user, "must be an auditor") if user && !%w[admin auditor].include?(user.role)
  end
end
