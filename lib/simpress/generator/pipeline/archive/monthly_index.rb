# frozen_string_literal: true

require "simpress/generator/pipeline/archive/base"
require "simpress/logger"

module Simpress
  module Generator
    module Pipeline
      module Archive
        class MonthlyIndex < Simpress::Generator::Pipeline::Archive::Base
          def self.generate_html(monthly_archives)
            monthly_archives.each do |(year, month), entries_by_monthly|
              key = "#{year}/#{month}"
              prefix = "/archives/#{year}/#{month.to_s.rjust(2, '0')}"
              each_page(entries_by_monthly, prefix) do |slice, paginator|
                write_html(paginator.current_page, template: "index", key: key, entries: slice, paginator: paginator) do |file|
                  Simpress::Logger.verbose { "[BUILD ARCHIVE]: #{file}" }
                end
              end
            end
          end

          def self.generate_json(monthly_archives)
            monthly_archives.each do |(year, month), entries_by_monthly|
              prefix = "/archives/#{year}/#{month.to_s.rjust(2, '0')}"
              each_page(entries_by_monthly, prefix) do |entries, paginator|
                data = { total_pages: paginator.maxpage, entries: entries }
                write_json(path(paginator.prefix).path(paginator.page), data, keys: DATA_JSON_KEYS) do |file|
                  Simpress::Logger.verbose { "[BUILD ARCHIVE]: #{file}" }
                end
              end
            end
          end
        end
      end
    end
  end
end
