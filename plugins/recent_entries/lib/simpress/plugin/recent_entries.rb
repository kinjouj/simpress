# frozen_string_literal: true

require "simpress/config"
require "simpress/json"
require "simpress/plugin"
require "simpress/writer"

module Simpress
  module Plugin
    class RecentEntries
      extend Simpress::Plugin

      LIMIT = 5

      def self.run(entries)
        recent_entries = entries.select(&:index).take(LIMIT)
        recent_entries.map!(&:to_link)

        case Simpress::Config.mode
        when "html"
          bind_context(recent_entries: recent_entries)
        when "json"
          Simpress::Writer.write("recent_entries.json", Simpress::JSON.dump(recent_entries))
        else
          raise "Unknown mode: #{Simpress::Config.mode}"
        end
      end
    end
  end
end
