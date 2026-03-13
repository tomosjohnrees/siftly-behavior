# frozen_string_literal: true

require "siftly"

require_relative "behavior/version"
require_relative "behavior/helpers"
require_relative "behavior/honeypot_filled_filter"
require_relative "behavior/submitted_too_fast_filter"
require_relative "behavior/repeat_submission_fingerprint_filter"
require_relative "behavior/ip_rate_burst_filter"

module Siftly
  module Behavior
    FILTERS = [
      HoneypotFilledFilter,
      SubmittedTooFastFilter,
      RepeatSubmissionFingerprintFilter,
      IpRateBurstFilter
    ].freeze

    def self.register!
      FILTERS.each do |filter|
        Siftly::Registry.register(filter, replace: true, metadata: { plugin: :behavior })
      end
    end
  end
end

Siftly::Behavior.register!
