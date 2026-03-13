# frozen_string_literal: true

module Siftly
  module Behavior
    class HoneypotFilledFilter < Siftly::Filter
      register_as :honeypot_filled

      def call(value:, attribute: nil, record: nil, context: {})
        honeypot_values = [context[:honeypot], context[:honeypot_value]]
        honeypot_values.concat(Array(context[:honeypot_fields]&.values))
        matched_values = honeypot_values.reject { |entry| Helpers.blank?(entry) }
        matched = matched_values.any?

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 1.5).to_f : 0.0,
          reason: matched ? "Hidden honeypot fields were filled" : nil,
          metadata: { matched_values: matched_values, attribute: attribute, context_keys: context.keys }
        )
      end
    end
  end
end
