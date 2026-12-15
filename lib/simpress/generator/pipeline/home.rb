# frozen_string_literal: true

require "simpress/generator/pipeline/base"
require "simpress/logger"

module Simpress
  module Generator
    module Pipeline
      class Home < Simpress::Generator::Pipeline::Base
        def self.generate_html(entries)
          per_page = Simpress::Config.paginate
          paginator = Simpress::Paginator.new(page: 1, maxpage: entries.size.ceildiv(per_page)) unless entries.empty?
          write_html("/index.html", template: "home", entries: entries.first(per_page), paginator: paginator) do |file|
            Simpress::Logger.verbose { "[BUILD HOME]: #{file}" }
          end
        end

        def self.generate_json(_entries); end
      end
    end
  end
end
