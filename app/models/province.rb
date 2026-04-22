class Province < ApplicationRecord
  # Province model for Canadian provinces with tax rates
	CODE_FORMAT = /\A[A-Z]{2}\z/.freeze

	has_many :addresses, dependent: :restrict_with_error
	has_many :orders, dependent: :restrict_with_error

	validates :name, :code, presence: true
	validates :name, uniqueness: true, length: { minimum: 2, maximum: 100 }
	validates :code, uniqueness: true, length: { is: 2 }
	validates :code, format: { with: CODE_FORMAT, message: "must be a two-letter uppercase code" }
	validates :gst_rate, :pst_rate, :hst_rate,
						numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
	validate :combined_tax_rate_within_bounds

	def total_rate
		gst_rate + pst_rate + hst_rate
	end

	def self.ransackable_attributes(_auth_object = nil)
		%w[code created_at gst_rate hst_rate id name pst_rate updated_at]
	end

	def self.ransackable_associations(_auth_object = nil)
		%w[addresses orders]
	end

	private

	def combined_tax_rate_within_bounds
		return unless gst_rate && pst_rate && hst_rate

		errors.add(:base, "combined tax rate must be less than or equal to 1") if gst_rate + pst_rate + hst_rate > 1
	end
end
