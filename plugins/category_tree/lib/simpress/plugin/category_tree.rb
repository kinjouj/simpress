# frozen_string_literal: true

require "simpress/json"
require "simpress/plugin"
require "simpress/taxonomy"
require "simpress/theme"
require "simpress/writer"

module Simpress
  module Plugin
    class CategoryTree
      extend Simpress::Plugin

      INDEX_FILE = "category_indexes.json"
      ORDER_KEY = "orders"

      class << self
        def run(*)
          nested_categories = build_nested_categories

          case Simpress::Config.mode
          when "html"
            process_html(nested_categories)
          when "json"
            process_json(nested_categories)
          else
            raise "Unknown mode: #{Simpress::Config.mode}"
          end
        end

        private

        def process_html(categories)
          bind_context(sidebar_categories_content: Simpress::Theme.render("sidebar_categories", categories: categories))
        end

        def process_json(categories)
          Simpress::Writer.write(
            "categories.json",
            Simpress::JSON.dump(categories, keys: Simpress::Taxonomy::Term::PERMITTED_JSON_KEYS)
          )
        end

        def build_nested_categories
          nested = Simpress::Taxonomy.fetch("categories").terms.each_with_object({}) {|(_, term), hash| hash[term.key] = term.dup }
          return nested.values unless File.exist?(INDEX_FILE)

          category_indexes = Simpress::JSON.load_file(INDEX_FILE)
          order = category_indexes.delete(ORDER_KEY)
          categories = nested.except(*attach_children(nested, category_indexes)).values
          order ? sort_categories(categories, order) : categories
        end

        def attach_children(nested, category_indexes)
          category_indexes.each_with_object(Set.new) do |(key, values), moved_keys|
            root = nested[key] or next
            values.each do |value|
              child = nested[value] or next
              root.children << child
              moved_keys << value
            end
          end
        end

        def sort_categories(categories, order)
          priority = order.each_with_index.to_h
          sorted = categories.sort_by.with_index {|term, i| [priority[term.key] || order.size, i] }
          sorted.each {|term| term.children.replace(sort_categories(term.children, order)) }
        end
      end
    end
  end
end
