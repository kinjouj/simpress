# frozen_string_literal: true

require "simpress/parser/markdown/renderer"

module Simpress
  module Parser
    module Markdown
      module Processor
        REDCARPET_OPTIONS = {
          autolink: true,
          fenced_code_blocks: true,
          highlight: true,
          no_intra_emphasis: true,
          strikethrough: true,
          tables: true
        }.freeze

        Result = Data.define(:content, :cover, :toc)

        class << self
          def render(data)
            renderer = Simpress::Parser::Markdown::Renderer.new
            content = ::Redcarpet::Markdown.new(renderer, REDCARPET_OPTIONS).render(data)
            Result.new(content, renderer.primary_image, renderer.toc)
          end
        end
      end
    end
  end
end
