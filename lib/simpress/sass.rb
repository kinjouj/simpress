# frozen_string_literal: true

require "sass-embedded"
require "simpress/config"
require "simpress/plugin"
require "simpress/writer"

module Simpress
  module Sass
    class << self
      def build_plugins
        File.write("scss/_plugins.scss", plugin_files.map {|path| %(@forward "../#{path}";\n) }.join)
      end

      def build
        css = ::Sass.compile("scss/style.scss", silence_deprecations: ["if-function"])
        Simpress::Writer.write("css/style.css", css.css)
      rescue ::Sass::CompileError => e
        raise e.full_message, cause: nil
      end

      private

      def plugin_files
        Simpress::Config.plugins.filter_map do |name|
          path = File.join(Simpress::Plugin.dir(name, "scss"), "_#{name}.scss")
          path if File.exist?(path)
        end
      end
    end
  end
end
