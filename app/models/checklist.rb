class Checklist < ApplicationRecord
  belongs_to :created_by, class_name: "User"
  has_many :checklist_items, -> { order(:position, :id) }, dependent: :destroy
  has_many :audits, dependent: :restrict_with_error
  validates :title, presence: true
end
