# frozen_string_literal: true

require_relative "test_helper"

class SiftlyBehaviorTest < Minitest::Test
  def test_honeypot_filled_filter_flags_hidden_values
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :honeypot_filled
    end

    result = Siftly.check(value: "hello", context: { honeypot: "bot filled this" })

    assert result.spam?
    assert_equal [:honeypot_filled], result.matches.map(&:filter)
  end

  def test_submitted_too_fast_filter_uses_elapsed_context
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :submitted_too_fast
    end

    result = Siftly.check(value: "hello", context: { submitted_in_ms: 300 })

    assert result.spam?
    assert_equal 300.0, result.matches.first.metadata[:submitted_in_ms]
  end

  def test_repeat_submission_fingerprint_filter_flags_recent_duplicates
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :repeat_submission_fingerprint
    end

    result = Siftly.check(value: "hello", context: { fingerprint_count: 3 })

    assert result.spam?
    assert_equal [:repeat_submission_fingerprint], result.matches.map(&:filter)
  end

  def test_ip_rate_burst_filter_uses_submission_count
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :ip_rate_burst
      config.filter :ip_rate_burst do |filter|
        filter.burst_threshold = 3
      end
    end

    result = Siftly.check(value: "hello", context: { ip_submission_count: 4, ip: "203.0.113.5" })

    assert result.spam?
    assert_equal "203.0.113.5", result.matches.first.metadata[:ip]
  end
end
