# frozen_string_literal: true

require "simpress/parser/markdown/renderer"

module Simpress
  module Plugin
    module CustomRenderer
      include Simpress::Parser::Markdown::Renderer::Extension

      CELL_ATTRIBUTES = {
        left: ' class="nowrap"',
        center: ' style="text-align: center"',
        right: ' style="text-align: right"'
      }.freeze

      def table_cell(content, alignment, header)
        tag = header ? "th" : "td"
        "<#{tag}#{CELL_ATTRIBUTES[alignment]}>#{content}</#{tag}>\n"
      end
    end
  end
end
