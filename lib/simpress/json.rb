# frozen_string_literal: true

require "oj"

Oj.default_options = {
  mode: :custom,
  use_to_json: false,
  use_as_json: true,
  time_format: :xmlschema
}

module Simpress
  module JSON
    class << self
      def dump(obj, options = {})
        Oj.dump(obj, **options)
      end

      def encode(data)
        dump(data, mode: :rails, escape_mode: :xss_safe)
      end

      def load(data, options = {})
        Oj.load(data, **options)
      end

      def load_file(data, options = {})
        load(File.read(data), options)
      end
    end

    module Serializable
      def as_json(options = {})
        to_h(options)
      end
    end
  end
end
