class Payment < ApplicationRecord
  belongs_to :order

  validates :provider, :status, :amount, presence: true
end
