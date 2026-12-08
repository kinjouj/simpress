# frozen_string_literal: true

require "simpress/parser/markdown/filter"

module Simpress
  module Plugin
    class InlineAlertFilter
      extend Simpress::Parser::Markdown::Filter

      INLINE_ALERT_REGEX = /^>[^\S\r\n]*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\][^\S\r\n]+(\S[^\r\n]*)/

      def self.preprocess(markdown)
        markdown.gsub(INLINE_ALERT_REGEX) { %(<div class="inline-alert" data-type="#{Regexp.last_match(1).downcase}"><i class="fa-solid fa-circle-exclamation"></i><span>#{Regexp.last_match(2)}</span></div>) }
      end
    end
  end
end
