class Province < ApplicationRecord
	has_many :addresses, dependent: :restrict_with_error
	has_many :orders, dependent: :restrict_with_error

	validates :name, :code, presence: true
	validates :code, uniqueness: true
	validates :gst_rate, :pst_rate, :hst_rate,
						numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

	def total_rate
		gst_rate + pst_rate + hst_rate
	end

	def self.ransackable_attributes(_auth_object = nil)
		%w[code created_at gst_rate hst_rate id name pst_rate updated_at]
	end

	def self.ransackable_associations(_auth_object = nil)
		%w[addresses orders]
	end
end
