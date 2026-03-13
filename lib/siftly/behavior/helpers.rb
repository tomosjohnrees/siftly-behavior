# frozen_string_literal: true

require "time"

module Siftly
  module Behavior
    module Helpers
      module_function

      def blank?(value)
        return true if value.nil?
        return value.strip.empty? if value.is_a?(String)
        return value.empty? if value.respond_to?(:empty?)

        false
      end

      def submitted_in_ms(context)
        return context[:submitted_in_ms].to_f if context.key?(:submitted_in_ms)
        return unless context[:rendered_at] && context[:submitted_at]

        ((Time.parse(context[:submitted_at].to_s) - Time.parse(context[:rendered_at].to_s)) * 1000.0).round(3)
      rescue ArgumentError
        nil
      end
    end
  end
end
