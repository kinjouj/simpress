# frozen_string_literal: true

require "cgi"
require "simpress/parser/markdown/filter"

module Simpress
  module Parser
    module Markdown
      class Renderer < ::Redcarpet::Render::HTML
        RENDERER_OPTIONS = {
          hard_wrap: true
        }.freeze

        CELL_ATTRIBUTES = {
          left: ' class="nowrap"',
          center: ' style="text-align: center"',
          right: ' style="text-align: right"'
        }.freeze

        attr_reader :primary_image, :toc

        def initialize(options = RENDERER_OPTIONS)
          super
          @primary_image = nil
          @toc = []
        end

        def preprocess(markdown)
          Simpress::Parser::Markdown::Filter.apply_preprocess(markdown)
        end

        def postprocess(document)
          Simpress::Parser::Markdown::Filter.apply_postprocess(document)
        end

        def header(text, header_level)
          tag = "h#{header_level}"
          return "<#{tag}>#{text}</#{tag}>" if header_level == 1

          id = "section-#{@toc.size + 1}"
          @toc << { id: id, text: text, level: header_level }
          %(<#{tag} id="#{id}">#{text}</#{tag}>)
        end

        def block_code(code, lang)
          lang ||= "text"
          %(<pre class="line-numbers"><code class="language-#{lang}">#{CGI.escapeHTML(code)}</code></pre>)
        end

        def image(path, title, alt)
          @primary_image ||= path
          %(<img src="#{path}" alt="#{alt}" title="#{title}" />)
        end

        def table_cell(content, alignment, header)
          tag = header ? "th" : "td"
          "<#{tag}#{CELL_ATTRIBUTES[alignment]}>#{content}</#{tag}>\n"
        end
      end
    end
  end
end
