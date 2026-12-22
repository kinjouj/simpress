# frozen_string_literal: true

require "simpress/json"

module Simpress
  class Entry
    include Simpress::JSON::Serializable

    ALLOWED_JSON_KEYS = [:id, :title, :date, :lastmod, :permalink, :taxonomies, :cover, :description, :content, :toc, :prev, :next].freeze

    attr_reader :id, :title, :date, :lastmod, :permalink, :taxonomies, :content, :description, :cover, :toc, :layout, :index, :draft, :markdown, :params
    attr_accessor :prev, :next

    def initialize(params)
      @params = params
      @id = params[:id]
      @title = params[:title]
      @date = params[:date]
      @lastmod = params[:lastmod]
      @permalink = params[:permalink]
      @taxonomies = params[:taxonomies]
      @content = params[:content]
      @description = params[:description]
      @cover = params[:cover]
      @toc = params[:toc]
      @layout = params[:layout]
      @index = params[:index]
      @draft = params[:draft]
      @markdown = params[:markdown]
    end

    def to_h(options = {})
      keys = [ALLOWED_JSON_KEYS & options.fetch(:keys, []), ALLOWED_JSON_KEYS].find(&:any?)
      keys.each_with_object({}) {|key, hash| hash[key] = public_send(key) } # rubocop:disable Style/ReduceToHash
    end

    def to_link
      Link.new(self)
    end

    class Link
      attr_reader :id, :title, :permalink, :cover

      def initialize(entry)
        @id = entry.id
        @title = entry.title
        @permalink = entry.permalink
        @cover = entry.cover
      end
    end

    private_constant :Link
  end
end
