# frozen_string_literal: true

require "test_helper"

class TestDateSlash < Minitest::Test
  using DateSlash

  def test_that_it_has_a_version_number
    refute_nil ::DateSlash::VERSION
  end

  def test_year_month_returns_prefix_with_integer_behavior
    prefix = 2026 / 8

    assert_instance_of DateSlash::DatePrefix, prefix
    assert_equal 253, prefix.to_i
    assert_equal "253", prefix.to_s
    assert_equal "253", prefix.inspect
  end

  def test_valid_year_month_day_returns_date
    assert_equal Date.new(2026, 8, 18), 2026 / 8 / 18
    assert_equal Date.new(2024, 2, 29), 2024 / 2 / 29
    assert_instance_of Date, 2026 / 8 / 18
  end

  def test_invalid_year_falls_back_to_integer_division
    assert_equal 999, 999 / 1 / 1
    assert_equal 10_000, 10_000 / 1 / 1
  end

  def test_invalid_month_falls_back_to_integer_division
    assert_equal 155, 2026 / 13 / 1
    assert_raises(ZeroDivisionError) { 2026 / 0 / 1 }
  end

  def test_invalid_day_falls_back_to_integer_division
    assert_equal 34, 2026 / 2 / 29
    assert_equal 16, 2026 / 4 / 31
    assert_equal 31, 2026 / 2 / 32
    assert_equal(-253, 2026 / 8 / -1)
    assert_raises(ZeroDivisionError) { 2026 / 8 / 0 }
  end

  def test_four_or_more_terms_use_integer_division
    result = 9999 / 1 / 1 / 1 / 1 / 1
    result_with_invalid_initial_year = 10_148 / 5 / 3 / 1

    assert_equal 7, 2026 / 8 / 18 / 2
    assert_instance_of Integer, 2026 / 8 / 18 / 2
    assert_equal 9999, result
    assert_equal 676, result_with_invalid_initial_year
    assert_predicate result, :integer?
    refute_kind_of Date, result
    refute_kind_of Date, result_with_invalid_initial_year
  end

  def test_non_matching_division_falls_back_to_integer_division
    assert_equal 5, 10 / 2
    assert_equal 155, 2026 / 13
  end
end
