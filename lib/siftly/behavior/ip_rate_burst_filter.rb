# frozen_string_literal: true

module Siftly
  module Behavior
    class IpRateBurstFilter < Siftly::Filter
      register_as :ip_rate_burst

      def call(value:, attribute: nil, record: nil, context: {})
        submission_count = context[:ip_submission_count].to_i
        threshold = config.fetch(:burst_threshold, 5).to_i
        matched = submission_count >= threshold

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 1.0).to_f : 0.0,
          reason: matched ? "IP address is submitting at a burst rate" : nil,
          metadata: { ip_submission_count: submission_count, threshold: threshold, ip: context[:ip] || context[:user_ip] }
        )
      end
    end
  end
end
