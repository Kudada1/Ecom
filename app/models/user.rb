class User < ApplicationRecord
  # User model with Devise authentication and postal code validation
  include PostalCodeValidatable

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :province
  has_many :addresses, dependent: :destroy
  has_many :orders, dependent: :nullify
  has_one :cart, dependent: :destroy

  validates :province, presence: true
  validates_canadian_postal_code :postal_code, allow_blank: true

  def self.ransackable_attributes(_auth_object = nil)
    %w[address_line1 address_line2 city created_at email id postal_code province_id remember_created_at reset_password_sent_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[addresses cart orders province]
  end
end
