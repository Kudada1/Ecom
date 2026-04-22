class Product < ApplicationRecord
  # Product model with SKU validation and image attachment
  SKU_FORMAT = /\A[A-Z0-9]+(?:-[A-Z0-9]+)*\z/.freeze

  belongs_to :category
  has_one_attached :image
  has_many :cart_items, dependent: :restrict_with_error
  has_many :order_items, dependent: :restrict_with_error

  validates :name, :description, :sku, :price, presence: true
  validates :sku, uniqueness: true
  validates :sku, format: { with: SKU_FORMAT, message: "must use uppercase letters, numbers, and hyphens only" }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0, only_integer: true }

  scope :active, -> { where(active: true) }

  def self.ransackable_attributes(_auth_object = nil)
    %w[active category_id created_at description id name price sku stock_quantity updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[category cart_items order_items]
  end
end
