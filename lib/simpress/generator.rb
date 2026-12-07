# frozen_string_literal: true

require "simpress/config"
require "simpress/generator/pipeline"
require "simpress/parser"
require "simpress/plugin"
require "simpress/entry"
require "simpress/taxonomy"
require "simpress/theme"

module Simpress
  module Generator
    class << self
      def generate
        entries = []
        Dir.glob("**/*.{markdown,md}", base: Simpress::Config.source_dir) do |file|
          entry = Simpress::Parser.parse(file)
          next if entry.draft

          entries << entry
        end

        entries.sort_by!.with_index {|entry, i| [-entry.date.to_i, i] }
        entries.each {|entry| Simpress::Taxonomy.register(entry.taxonomies, entry) }
        process_and_generate(entries)
      end

      private

      def process_and_generate(entries)
        build_entry_relations!(entries)
        Simpress::Plugin.process(entries)
        Simpress::Generator::Pipeline.generate(entries)
        Simpress::Theme.clear
      end

      def build_entry_relations!(entries)
        [nil, *entries.select(&:index), nil].each_cons(3) do |newer, entry, older|
          entry.prev = older&.to_link
          entry.next = newer&.to_link
        end
      end
    end
  end
end
