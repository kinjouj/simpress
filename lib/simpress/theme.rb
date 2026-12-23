# frozen_string_literal: true

require "simpress/config"
require "simpress/context"

module Simpress
  module Theme
    class << self
      def render(template, data)
        hash = Simpress::Context.to_h.merge(data)
        content = render_internal(template, Scope.new(hash))
        render_internal("layout", Scope.new(hash.merge(content: content)))
      end

      def render_partial(template, data)
        render_internal(template, Scope.new(data))
      end

      def clear
        @tilt_caches = nil
      end

      private

      def render_internal(template, scope)
        filename = "#{Simpress::Config.theme_dir}/#{template}.erb"
        tilt = (@tilt_caches ||= {})[filename] ||= Tilt::ErubiTemplate.new(filename, escape: true, default_encoding: "UTF-8")
        tilt.render(scope)
      end
    end

    module Helper
      def self.included(base)
        return unless base.instance_of?(Module)

        Scope.include(base)
      end
    end

    class Scope
      include Simpress::Theme::Helper

      def initialize(data = {})
        data.each {|k, v| instance_variable_set("@#{k}", v) }
      end
    end

    private_constant :Scope
  end
end
