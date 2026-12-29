# frozen_string_literal: true

require "simpress/config"
require "simpress/context"

module Simpress
  module Theme
    class << self
      def render(template, data)
        hash = Simpress::Context.to_h.merge!(data)
        content = render_internal(template, Scope.new(hash))
        hash[:content] = content
        render_internal("layout", Scope.new(hash))
      end

      def render_partial(template, data)
        render_internal(template, Scope.new(data))
      end

      def clear
        @tilt_caches = nil
      end

      private

      def render_internal(template, scope)
        tilt = (@tilt_caches ||= {})[template] ||= create_tilt(template)
        tilt.render(scope)
      end

      def create_tilt(template)
        Tilt::ErubiTemplate.new("#{Simpress::Config.theme_dir}/#{template}.erb", escape: true, default_encoding: "UTF-8")
      end
    end

    module Helper
      def self.===(mod)
        mod.instance_of?(Module) && mod < self
      end

      def self.register_helper(mod)
        Scope.include(mod)
      end
    end

    class Scope
      include Simpress::Theme::Helper

      IVAR_NAMES = Hash.new {|names, key| names[key] = :"@#{key}" }

      def initialize(data = {})
        data.each {|k, v| instance_variable_set(IVAR_NAMES[k], v) }
      end
    end

    private_constant :Scope
  end
end
