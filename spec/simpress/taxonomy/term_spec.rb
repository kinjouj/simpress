# frozen_string_literal: true

require "simpress/entry"
require "simpress/taxonomy/term"

describe Simpress::Taxonomy::Term do
  let(:term) do
    described_class.new("Ruby on Rails")
  end

  describe "#initialize" do
    it "sets the properties" do
      expect(term).to have_attributes(key: "ruby-on-rails", name: "Ruby on Rails", entries: [], children: [])
    end
  end

  describe "#initialize_copy" do
    it "returns a copy with its own empty children" do
      term.children << described_class.new("Child")

      copy = term.dup
      expect(copy.children).to eq []
      expect { copy.children << described_class.new("Other") }.not_to change(term, :children)
    end
  end

  describe "#count" do
    let(:term) do
      build(:term, entries: build_list(:entry, 2))
    end

    it "returns the entry count" do
      expect(term.count).to eq 2
    end
  end

  describe "#to_h" do
    context "when no options are given" do
      it "returns the default keys" do
        result = term.to_h
        expect(result.keys).to contain_exactly(:key, :name)
      end
    end

    context "when allowed keys are given" do
      it "returns the requested keys" do
        result = term.to_h(keys: [:key, :count])
        expect(result.keys).to contain_exactly(:key, :count)
      end
    end

    context "when the given keys contain no term keys" do
      it "returns the default keys" do
        result = term.to_h(keys: [:id, :title])
        expect(result.keys).to contain_exactly(:key, :name)
      end
    end

    context "when children exist" do
      let(:child_term) do
        described_class.new("Child")
      end

      it "converts children to hashes" do
        term.children << child_term
        result = term.to_h(keys: [:name, :children])
        expect(result[:children]).to eq [{ name: "Child", children: [] }]
      end
    end
  end
end
