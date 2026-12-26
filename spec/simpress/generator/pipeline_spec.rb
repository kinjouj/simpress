# frozen_string_literal: true

require "simpress/entry"
require "simpress/generator/pipeline"

describe Simpress::Generator::Pipeline do
  let(:taxonomy) do
    build(:taxonomy)
  end

  before do
    allow(Simpress::Config).to receive(:paginate).and_return(10)
    allow(Simpress::Taxonomy).to receive(:taxonomies).and_return([taxonomy])
    allow(Simpress::Generator::Pipeline::Permalink).to receive(:generate)
    allow(Simpress::Generator::Pipeline::Archive::EntryIndex).to receive(:generate)
    allow(Simpress::Generator::Pipeline::Archive::MonthlyIndex).to receive(:generate)
    allow(Simpress::Generator::Pipeline::Archive::TaxonomyIndex).to receive(:generate)
  end

  after do
    Simpress::Taxonomy.clear
  end

  describe ".generate" do
    let(:entry1) do
      build(:entry, date: Time.new(2026, 1, 15))
    end

    let(:entry2) do
      build(:entry, date: Time.new(2026, 1, 10))
    end

    it "generates entry pages and archives" do
      entries = [entry1, entry2]
      described_class.generate(entries)

      expect(Simpress::Generator::Pipeline::Permalink).to have_received(:generate).with(entry1)
      expect(Simpress::Generator::Pipeline::Permalink).to have_received(:generate).with(entry2)
      expect(Simpress::Generator::Pipeline::Archive::MonthlyIndex).to have_received(:generate).with({ [2026, 1] => entries })
      expect(Simpress::Generator::Pipeline::Archive::EntryIndex).to have_received(:generate).with(entries)
      expect(Simpress::Generator::Pipeline::Archive::TaxonomyIndex).to have_received(:generate).with([taxonomy])
    end

    context "when an entry isn't indexed" do
      let(:unindexed_entry) do
        build(:entry, index: false)
      end

      it "generates only its entry page" do
        described_class.generate([unindexed_entry])

        expect(Simpress::Generator::Pipeline::Permalink).to have_received(:generate).with(unindexed_entry)
        expect(Simpress::Generator::Pipeline::Archive::EntryIndex).to have_received(:generate).with([])
        expect(Simpress::Generator::Pipeline::Archive::MonthlyIndex).to have_received(:generate).with({})
      end
    end

    context "when paginate is 0" do
      before do
        allow(Simpress::Config).to receive(:paginate).and_return(0)
      end

      it "generates only entry pages" do
        described_class.generate([entry1])

        expect(Simpress::Generator::Pipeline::Permalink).to have_received(:generate).with(entry1)
        expect(Simpress::Generator::Pipeline::Archive::EntryIndex).not_to have_received(:generate)
        expect(Simpress::Generator::Pipeline::Archive::MonthlyIndex).not_to have_received(:generate)
        expect(Simpress::Generator::Pipeline::Archive::TaxonomyIndex).not_to have_received(:generate)
      end
    end
  end
end
