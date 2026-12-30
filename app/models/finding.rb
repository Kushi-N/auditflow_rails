class Finding < ApplicationRecord
  belongs_to :audit
  belongs_to :created_by, class_name: "User"
  has_many_attached :documents
  validates :title, :description, presence: true
  validates :severity, inclusion: {in: %w[low medium high critical]}
  validates :status, inclusion: {in: %w[open resolved verified]}
end
