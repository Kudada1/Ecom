class Payment < ApplicationRecord
  # Payment model for processing orders with Stripe integration
  belongs_to :order

  validates :order, presence: true
  validates :provider, :status, :amount, presence: true
  validates :provider, :status, length: { minimum: 1, maximum: 50 }
  validates :amount, numericality: { greater_than_or_equal_to: 0.01, less_than_or_equal_to: 9999999.99 }
  validates :provider_payment_id, uniqueness: true, allow_blank: true, length: { maximum: 255 }
  validates :provider_customer_id, length: { maximum: 255 }, allow_blank: true
end
