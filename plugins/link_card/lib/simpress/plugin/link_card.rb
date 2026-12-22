# frozen_string_literal: true

require "simpress/path"
require "simpress/plugin"
require "simpress/parser/markdown/filter"

module Simpress
  module Plugin
    class LinkCard
      extend Simpress::Plugin

      MARKER_REGEX = %r{<!--link-card:(/\S*?)-->}

      class << self
        def run(entries)
          index = entries.to_h {|entry| [entry.permalink, entry] }
          entries.each do |entry|
            entry.content.gsub!(MARKER_REGEX) do |marker|
              target = index[Regexp.last_match(1)]
              target ? build_card(target) : marker
            end
          end
        end

        private

        def build_card(entry)
          %(<div class="link-card"><a href="#{Simpress::Path.wrap(entry.permalink).with_ext('html')}"><img src="#{entry.cover}" alt="" />#{entry.title}</a>#{entry.description}</div>)
        end
      end

      class Filter
        extend Simpress::Parser::Markdown::Filter

        LINK_REGEX = %r{^@\[\]\((/[^)\s"]*)\)[^\S\n]*$}

        def self.preprocess(markdown)
          markdown.gsub(LINK_REGEX, %(<!--link-card:\\1-->))
        end
      end
    end
  end
end
