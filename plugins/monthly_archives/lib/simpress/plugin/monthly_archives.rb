# frozen_string_literal: true

require "simpress/config"
require "simpress/json"
require "simpress/plugin"
require "simpress/theme"
require "simpress/writer"

module Simpress
  module Plugin
    class MonthlyArchives
      extend Simpress::Plugin

      def self.run(entries)
        archives = entries.select(&:index).map!(&:date).group_by(&:year).transform_values! {|dates| dates.reverse!.map!(&:month).tally }

        case Simpress::Config.mode
        when "html"
          bind_context(monthly_archives_content: Simpress::Theme.render_partial("monthly_archives", archives: archives))
        when "json"
          Simpress::Writer.write("monthly_archives.json", Simpress::JSON.dump(archives))
        else
          raise "Unknown mode: #{Simpress::Config.mode}"
        end
      end
    end
  end
end
