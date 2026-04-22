class Category < ApplicationRecord
  # Category model for organizing products with slug validation
	SLUG_FORMAT = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/.freeze

	has_many :products, dependent: :restrict_with_error

	validates :name, presence: true, uniqueness: true, length: { minimum: 2, maximum: 255 }
	validates :slug, presence: true, uniqueness: true, length: { minimum: 2, maximum: 255 }
	validates :slug, format: { with: SLUG_FORMAT, message: "must use lowercase letters, numbers, and hyphens only" }

	before_validation :set_slug

	def self.ransackable_attributes(_auth_object = nil)
		%w[created_at id name slug updated_at]
	end

	def self.ransackable_associations(_auth_object = nil)
		%w[products]
	end

	private

	def set_slug
		self.slug = name.to_s.parameterize if slug.blank? && name.present?
	end
end
