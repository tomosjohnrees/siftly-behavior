# frozen_string_literal: true

module Siftly
  module Behavior
    class SubmittedTooFastFilter < Siftly::Filter
      register_as :submitted_too_fast

      def call(value:, attribute: nil, record: nil, context: {})
        elapsed_ms = Helpers.submitted_in_ms(context)
        threshold = config.fetch(:min_submit_time_ms, 2500).to_f
        matched = !elapsed_ms.nil? && elapsed_ms < threshold

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 0.9).to_f : 0.0,
          reason: matched ? "Form submission arrived too quickly to look human" : nil,
          metadata: { submitted_in_ms: elapsed_ms, min_submit_time_ms: threshold, attribute: attribute, context_keys: context.keys }
        )
      end
    end
  end
end
