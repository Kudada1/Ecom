class Address < ApplicationRecord
  include PostalCodeValidatable

  belongs_to :user
  belongs_to :province

  validates :line1, :city, :postal_code, presence: true
  validates_canadian_postal_code :postal_code
end
