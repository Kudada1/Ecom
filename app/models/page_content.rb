class PageContent < ApplicationRecord
	PAGE_KEYS = %w[about contact].freeze

	validates :key, presence: true, uniqueness: true, inclusion: { in: PAGE_KEYS }
	validates :title, :body, presence: true
	validates :title, length: { minimum: 2, maximum: 255 }
	validates :body, length: { minimum: 10, maximum: 100000 }
	validates :published, inclusion: { in: [true, false] }

	scope :published, -> { where(published: true) }

	def self.ransackable_attributes(_auth_object = nil)
		%w[body created_at id key published title updated_at]
	end

	def self.ransackable_associations(_auth_object = nil)
		[]
	end
end
