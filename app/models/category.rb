class Category < ApplicationRecord
	has_many :products, dependent: :restrict_with_error

	validates :name, presence: true, uniqueness: true
	validates :slug, presence: true, uniqueness: true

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
