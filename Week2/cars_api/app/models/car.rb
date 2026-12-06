class Car < ApplicationRecord
  belongs_to :dealer
  validates :make, :model, :year, :dealer_id,  presence: true
end
