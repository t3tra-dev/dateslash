# frozen_string_literal: true

require "date"
require_relative "dateslash/date_prefix"
require_relative "dateslash/version"

module DateSlash
  class Error < StandardError; end

  YEAR_RANGE = (1000..9999)
  MONTH_RANGE = (1..12)
  DAY_RANGE = (1..31)

  refine Integer do
    def /(other)
      if DateSlash::YEAR_RANGE.cover?(self) &&
          other.is_a?(Integer) &&
          DateSlash::MONTH_RANGE.cover?(other)
        DateSlash::DatePrefix.new(self, other, div(other))
      else
        quotient = super
        DateSlash::DivisionResult.wrap(quotient)
      end
    end
  end
end
