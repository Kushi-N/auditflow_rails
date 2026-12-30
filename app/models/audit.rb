class Audit < ApplicationRecord
  STATUSES = %w[scheduled in_progress awaiting_review changes_requested approved].freeze
  belongs_to :checklist
  belongs_to :created_by, class_name: "User"
  belongs_to :auditee, class_name: "User"
  belongs_to :reviewer, class_name: "User"
  has_many :audit_assignments, dependent: :destroy
  has_many :auditors, through: :audit_assignments, source: :user
  has_many :audit_responses, dependent: :destroy
  has_many :findings, dependent: :destroy
  has_many :schedule_changes, dependent: :destroy
  has_many_attached :documents
  validates :title, :scheduled_at, presence: true
  validates :status, inclusion: {in: STATUSES}
  validate :people_roles
  def people_roles
    errors.add(:auditee, "must have auditee role") if auditee && auditee.role != "auditee"
    errors.add(:reviewer, "must have reviewer or admin role") if reviewer && !%w[reviewer admin].include?(reviewer.role)
  end
  def auditor?(user) = user && (user.admin? || auditors.exists?(id: user.id))
  def visible_to?(user) = user && (user.admin? || created_by_id == user.id || auditee_id == user.id || reviewer_id == user.id || auditor?(user))
  def editable_by?(user) = auditor?(user) && %w[scheduled in_progress changes_requested].include?(status)
end
