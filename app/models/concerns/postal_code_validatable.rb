module PostalCodeValidatable
  # Concern for validating Canadian postal codes
  extend ActiveSupport::Concern

  CANADIAN_POSTAL_CODE_REGEX = /\A[ABCEGHJ-NPRSTVXY]\d[ABCEGHJ-NPRSTV-Z][ -]?\d[ABCEGHJ-NPRSTV-Z]\d\z/i

  included do
    before_validation :normalize_postal_code
  end

  class_methods do
    def validates_canadian_postal_code(attribute, allow_blank: false)
      validates attribute,
                format: { with: CANADIAN_POSTAL_CODE_REGEX, message: "must be a valid Canadian postal code" },
                allow_blank: allow_blank
    end
  end

  private

  def normalize_postal_code
    return if postal_code.blank?

    compact_postal_code = postal_code.to_s.upcase.delete(" ")
    return unless compact_postal_code.length == 6

    self.postal_code = "#{compact_postal_code[0, 3]} #{compact_postal_code[3, 3]}"
  end
end