# frozen_string_literal: true

require "simpress/config"
require "simpress/context"
require "simpress/logger"
require "simpress/parser/markdown/filter"
require "simpress/theme"

module Simpress
  module Plugin
    class Base
      class << self
        def ===(klass)
          klass.is_a?(Class) && klass < self
        end

        def run(entries = [])
          raise NotImplementedError
        end

        def bind_context(args)
          Simpress::Context.update(args)
        end
      end
    end

    class << self
      def registered_plugins
        @registered_plugins ||= Set.new
      end

      def dir(name, sub)
        File.join(Simpress::Config.plugin_dir, name, sub)
      end

      def dirs(sub)
        Simpress::Config.plugins.filter_map do |name|
          path = dir(name, sub)
          path if Dir.exist?(path)
        end
      end

      def load
        @loader = Zeitwerk::Loader.new
        @loader.on_load {|_cpath, value, _abspath| register(value) }
        dirs("lib").each {|dir| @loader.push_dir(dir) }
        @loader.setup
        @loader.eager_load
      end

      def process(entries)
        registered_plugins.each {|klass| klass.run(entries) }
      end

      def clear
        Simpress::Parser::Markdown::Filter.clear
        @loader&.unload
        @registered_plugins&.clear
        @loader = nil
      end

      private

      def register(value)
        candidates(value).each do |klass|
          case klass
          when Simpress::Plugin::Base
            registered_plugins << klass
          when Simpress::Parser::Markdown::Filter::Base
            Simpress::Parser::Markdown::Filter.registered_filters << klass
          when Simpress::Theme::Helper
            Simpress::Theme::Helper.register_helper(klass)
          else
            next
          end

          Simpress::Logger.debug("REGISTER PLUGIN: #{klass}")
        end
      end

      def candidates(value)
        return [value] unless value.is_a?(Module)

        names = value.constants(false).reject {|name| value.autoload?(name) }
        [value, *names.map {|name| value.const_get(name) }]
      end
    end
  end
end
