# frozen_string_literal: true

require "simpress/config"
require "simpress/context"
require "simpress/logger"
require "simpress/parser/markdown/filter"

module Simpress
  module Plugin
    def run(entries = [])
      raise NotImplementedError
    end

    def bind_context(args)
      Simpress::Context.update(args)
    end

    class << self
      def register_plugins
        @register_plugins ||= Set.new
      end

      def path(name, *sub)
        File.join(Simpress::Config.plugin_dir, name, *sub)
      end

      def dirs(sub)
        Simpress::Config.plugins.filter_map do |name|
          dir = path(name, sub)
          dir if Dir.exist?(dir)
        end
      end

      def load
        @loader = Zeitwerk::Loader.new
        @loader.on_load {|_cpath, value, _abspath| register(value) }
        dirs("lib").each {|dir| @loader.push_dir(dir) }
        @loader.setup
        @loader.eager_load
      end

      def register(value)
        values = [value]
        value.constants(false).each {|name| values << value.const_get(name) unless value.autoload?(name) } if value.is_a?(Module)
        values.each do |klass|
          case klass
          when Simpress::Plugin
            Simpress::Logger.debug("REGISTER PLUGIN: #{klass}")
            register_plugins << klass
          when Simpress::Parser::Markdown::Filter
            Simpress::Logger.debug("REGISTER FILTER: #{klass}")
            Simpress::Parser::Markdown::Filter.register_filters << klass
          end
        end
      end

      def process(entries = [])
        register_plugins.each {|klass| klass.run(entries) }
      end

      def clear
        Simpress::Parser::Markdown::Filter.clear
        @loader&.unload
        @register_plugins&.clear
        @loader = nil
      end
    end
  end
end
