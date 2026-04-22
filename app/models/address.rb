class Address < ApplicationRecord
  # Address model with postal code validation for Canadian addresses
  include PostalCodeValidatable

  belongs_to :user
  belongs_to :province

  validates :user, :province, presence: true
  validates :line1, :city, :postal_code, presence: true
  validates :line1, :city, length: { minimum: 2, maximum: 255 }
  validates :line2, length: { maximum: 255 }, allow_blank: true
  validates :postal_code, length: { maximum: 10 }
  validates_canadian_postal_code :postal_code
end
