# frozen_string_literal: true

module DateSlash
  class DivisionValue < Numeric
    def initialize(quotient)
      @quotient = quotient
    end

    def ==(other) = @quotient == other
    def <=>(other) = @quotient <=> other
    def coerce(other) = [other, @quotient]
    def inspect = @quotient.inspect
    def to_s = @quotient.to_s
    def to_i = @quotient.to_i
    def to_int = @quotient.to_int
    def to_f = @quotient.to_f
    def integer? = @quotient.integer?

    def respond_to_missing?(name, include_private = false)
      @quotient.respond_to?(name, include_private) || super
    end

    def method_missing(name, ...)
      return super unless @quotient.respond_to?(name)

      @quotient.public_send(name, ...)
    end
  end

  class DivisionResult < DivisionValue
    def self.wrap(quotient)
      return new(quotient) if quotient.is_a?(Integer) && DateSlash::YEAR_RANGE.cover?(quotient)

      quotient
    end

    def /(other)
      self.class.wrap(@quotient / other)
    end
  end

  module DateDivisionFallback
    def /(other)
      DivisionResult.wrap(@dateslash_division_quotient / other)
    end
  end

  class DatePrefix
    def initialize(year, month, quotient)
      @year = year
      @month = month
      @quotient = quotient
    end

    def /(other)
      day = other
      valid_day = day.is_a?(Integer) && DateSlash::DAY_RANGE.cover?(day)
      return @quotient / day unless valid_day && Date.valid_date?(@year, @month, day)

      Date.new(@year, @month, day).tap do |date|
        date.instance_variable_set(:@dateslash_division_quotient, @quotient / day)
        date.extend(DateDivisionFallback)
      end
    end

    def inspect = @quotient.inspect
    def to_s = @quotient.to_s
    def to_i = @quotient
    def to_int = @quotient
  end
end
