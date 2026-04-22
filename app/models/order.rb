class Order < ApplicationRecord
  # Order model with status tracking and payment associations
  include PostalCodeValidatable

  belongs_to :user
  belongs_to :province
  has_many :order_items, dependent: :destroy
  has_many :payments, dependent: :destroy

  enum :status, { unpaid: 0, paid: 1, shipped: 2 }, default: :unpaid

  validates :user, :province, presence: true
  validates :address_line1, :city, :postal_code, :subtotal, :gst_amount, :pst_amount, :hst_amount, :total_tax, :total_amount, presence: true
  validates :address_line1, :city, length: { minimum: 2, maximum: 255 }
  validates :address_line2, length: { maximum: 255 }, allow_blank: true
  validates :postal_code, length: { maximum: 10 }
  validates_canadian_postal_code :postal_code
  validates :subtotal, :gst_amount, :pst_amount, :hst_amount, :total_tax, :total_amount,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 9999999.99 }
  validates :status, inclusion: { in: statuses.keys }
  validates :paid_at, allow_nil: true
  validates :stripe_customer_id, :stripe_payment_intent_id, length: { maximum: 255 }, allow_blank: true

  def self.ransackable_attributes(_auth_object = nil)
    %w[address_line1 address_line2 city created_at gst_amount hst_amount id paid_at postal_code province_id pst_amount status stripe_checkout_session_id stripe_customer_id stripe_payment_intent_id subtotal total user_id updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[order_items payments province user]
  end
end
