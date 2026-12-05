# frozen_string_literal: true

require "simpress/generator/pipeline/archive/base"
require "simpress/logger"

module Simpress
  module Generator
    module Pipeline
      module Archive
        class TaxonomyIndex < Simpress::Generator::Pipeline::Archive::Base
          def self.generate_html(taxonomies)
            taxonomies.each do |taxonomy|
              taxonomy.terms.each_value do |term|
                prefix = "/archives/#{taxonomy.name}/#{term.key}"
                each_page(term.entries, prefix) do |entries, paginator|
                  write_html(paginator.current_page, template: "index", key: term.name, entries: entries, paginator: paginator) do |file|
                    Simpress::Logger.verbose { "[BUILD TAXONOMY]: #{file}" }
                  end
                end
              end
            end
          end

          def self.generate_json(taxonomies)
            taxonomies.each do |taxonomy|
              taxonomy.terms.each_value do |term|
                prefix = "/archives/#{taxonomy.name}/#{term.key}"
                each_page(term.entries, prefix) do |entries, paginator|
                  data = { total_pages: paginator.maxpage, entries: entries }
                  write_json(path(paginator.prefix).path(paginator.page), data, keys: DATA_JSON_KEYS) do |file|
                    Simpress::Logger.verbose { "[BUILD TAXONOMY]: #{file}" }
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end
