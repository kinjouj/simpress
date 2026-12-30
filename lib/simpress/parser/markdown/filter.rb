# frozen_string_literal: true

module Simpress
  module Parser
    module Markdown
      module Filter
        class Base
          class << self
            def ===(klass)
              klass.is_a?(Class) && klass < self
            end

            def preprocess(data)
              data
            end

            def postprocess(data)
              data
            end
          end
        end

        class << self
          def registered_filters
            @registered_filters ||= Set.new
          end

          def apply_preprocess(body)
            apply(body) {|klass, data| klass.preprocess(data) }
          end

          def apply_postprocess(body)
            apply(body) {|klass, data| klass.postprocess(data) }
          end

          def clear
            registered_filters.clear
          end

          private

          def apply(body)
            registered_filters.each do |klass|
              res = yield(klass, body)
              body = res if res.is_a?(String)
            end

            body
          end
        end
      end
    end
  end
end
