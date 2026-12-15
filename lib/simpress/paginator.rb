# frozen_string_literal: true

module Simpress
  class Paginator
    DEFAULT_PREFIX = "/archives/page"

    attr_reader :page, :maxpage, :prefix

    def initialize(page:, maxpage:, prefix: nil)
      raise "page=#{page} is out of range (maxpage=#{maxpage})" if page <= 0 || page > maxpage

      @page = page
      @maxpage = maxpage
      @prefix = prefix || DEFAULT_PREFIX
    end

    def previous_page_exist?
      @page > 1
    end

    def next_page_exist?
      @page < @maxpage
    end

    def previous_page
      raise "Not Found previous page" unless previous_page_exist?

      if @page > 2
        page_path(@page - 1)
      elsif @prefix == DEFAULT_PREFIX
        "/"
      else
        File.dirname(page_path(1))
      end
    end

    def next_page
      raise "Not Found next page" unless next_page_exist?

      page_path(@page + 1)
    end

    def current_page
      page_path(@page)
    end

    private

    def page_path(page)
      page == 1 ? "#{@prefix}/index.html" : "#{@prefix}/#{page}.html"
    end
  end
end
