# frozen_string_literal: true

require "simpress/entry"

describe Simpress::Entry do
  let(:date) do
    Time.new(2026, 1, 1)
  end

  let(:lastmod) do
    Time.new(2026, 2, 1)
  end

  let(:params) do
    {
      id: "entry-123",
      title: "Sample Entry",
      date: date,
      lastmod: lastmod,
      permalink: "/sample-entry",
      description: "Short description",
      cover: "cover.png",
      layout: "default",
      index: true,
      draft: false,
      markdown: "Main content here",
      content: "<p>Main content here</p>",
      toc: [{ id: "section-1", text: "Heading", level: 2 }],
      taxonomies: { "categories" => [] },
      og_image: "/images/og.png"
    }
  end

  describe "#initialize" do
    it "sets the properties" do
      entry = described_class.new(params)
      expect(entry).to have_attributes(
        id: "entry-123",
        title: "Sample Entry",
        date: date,
        lastmod: lastmod,
        permalink: "/sample-entry",
        description: "Short description",
        cover: "cover.png",
        markdown: "Main content here",
        content: "<p>Main content here</p>",
        toc: [{ id: "section-1", text: "Heading", level: 2 }],
        taxonomies: { "categories" => [] },
        params: params,
        prev: nil,
        next: nil
      )
    end
  end

  describe "#to_h" do
    it "returns allowed json keys only" do
      entry = described_class.new(params)
      result = entry.to_h
      expect(result.keys).to match_array(described_class::ALLOWED_JSON_KEYS)
      expect(result).to include(id: "entry-123", prev: nil, next: nil)
    end

    context "when specific keys are requested" do
      it "narrows the keys" do
        entry = described_class.new(params)
        result = entry.to_h(keys: [:title, :permalink])
        expect(result.keys).to contain_exactly(:title, :permalink)
      end
    end

    context "when the given keys contain no entry keys" do
      it "returns the default keys" do
        entry = described_class.new(params)
        result = entry.to_h(keys: [:key, :name])
        expect(result.keys).to match_array(described_class::ALLOWED_JSON_KEYS)
      end
    end

    context "when prev and next are assigned" do
      it "includes them" do
        entry = described_class.new(params)
        entry.prev = described_class.new(id: "entry-789", title: "Older Entry", permalink: "/older-entry").to_link
        entry.next = described_class.new(id: "entry-456", title: "Newer Entry", permalink: "/newer-entry").to_link

        result = entry.to_h
        expect(result[:prev]).to have_attributes(id: "entry-789", title: "Older Entry", permalink: "/older-entry")
        expect(result[:next]).to have_attributes(id: "entry-456", title: "Newer Entry", permalink: "/newer-entry")
      end
    end
  end

  describe "#as_json" do
    it "returns the hash for the given keys" do
      entry = described_class.new(params)
      expect(entry.as_json(keys: [:title, :permalink]).keys).to contain_exactly(:title, :permalink)
    end
  end

  describe "#to_link" do
    let(:entry) do
      described_class.new(params)
    end

    it "returns a link to the entry" do
      expect(entry.to_link).to have_attributes(id: "entry-123", title: "Sample Entry", permalink: "/sample-entry", cover: "cover.png")
    end
  end
end
