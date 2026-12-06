class Car < ApplicationRecord
  belongs_to :dealer
  has_many :inspections
  validates :make, :model, :year, :dealer_id,  presence: true
  scope :available, -> { where(status: "available") }
  scope :cheaper_than, ->(amount) { where("price < ?", amount) }
end
