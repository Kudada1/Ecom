class Payment < ApplicationRecord
  # Payment model for processing orders with Stripe integration
  belongs_to :order

  validates :provider, :status, :amount, presence: true
  validates :amount, numericality: { greater_than_or_equal_to: 0 }
  validates :provider_payment_id, uniqueness: true, allow_blank: true
end
