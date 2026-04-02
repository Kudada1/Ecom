class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :product_name, :sku, :quantity, :unit_price, :line_total, presence: true
  validates :quantity, numericality: { greater_than: 0, only_integer: true }
end
