class User < ApplicationRecord
  has_secure_password
  ROLES = %w[admin auditor auditee reviewer].freeze
  validates :name, presence: true
  validates :email, presence: true, uniqueness: {case_sensitive: false}, format: {with: URI::MailTo::EMAIL_REGEXP}
  validates :role, inclusion: {in: ROLES}
  before_validation { self.email = email.to_s.strip.downcase }
  scope :auditors, -> { where(role: %w[admin auditor]) }
  scope :auditees, -> { where(role: "auditee") }
  scope :reviewers, -> { where(role: %w[admin reviewer]) }
  def admin? = role == "admin"
end
