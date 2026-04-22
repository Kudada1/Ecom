class Cart < ApplicationRecord
  belongs_to :user
  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  validates :user, presence: true

  def subtotal
    cart_items.sum("quantity * unit_price")
  end
end
