class ChecklistItem < ApplicationRecord
  belongs_to :checklist
  validates :question, presence: true
end
