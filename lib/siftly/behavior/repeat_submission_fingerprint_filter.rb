# frozen_string_literal: true

module Siftly
  module Behavior
    class RepeatSubmissionFingerprintFilter < Siftly::Filter
      register_as :repeat_submission_fingerprint

      def call(value:, attribute: nil, record: nil, context: {})
        fingerprint_count = context[:fingerprint_count].to_i
        duplicate_submission = context[:duplicate_submission]
        threshold = config.fetch(:fingerprint_threshold, 2).to_i
        matched = duplicate_submission || fingerprint_count >= threshold

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 0.8).to_f : 0.0,
          reason: matched ? "Submission fingerprint was recently repeated" : nil,
          metadata: { duplicate_submission: duplicate_submission, fingerprint_count: fingerprint_count, threshold: threshold }
        )
      end
    end
  end
end
