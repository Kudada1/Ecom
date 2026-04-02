class Order < ApplicationRecord
  belongs_to :user
  belongs_to :province
  has_many :order_items, dependent: :destroy
  has_many :payments, dependent: :destroy

  enum :status, { unpaid: 0, paid: 1, shipped: 2 }, default: :unpaid

  def self.ransackable_attributes(_auth_object = nil)
    %w[address_line1 address_line2 city created_at gst_amount hst_amount id paid_at postal_code province_id pst_amount status stripe_checkout_session_id stripe_customer_id stripe_payment_intent_id subtotal total user_id updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[order_items payments province user]
  end
end
