class ScheduleChange < ApplicationRecord
  belongs_to :audit
  belongs_to :changed_by, class_name: "User"
  validates :reason, presence: true
end
