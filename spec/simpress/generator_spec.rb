# frozen_string_literal: true

require "simpress/generator"

describe Simpress::Generator do
  let(:entry1) do
    build(:entry, date: Time.new(2025, 1, 1))
  end

  let(:entry2) do
    build(:entry, date: Time.new(2025, 6, 1))
  end

  before do
    allow(Dir).to receive(:glob).and_yield("draft.markdown").and_yield("entry1.markdown").and_yield("entry2.markdown")
    allow(Simpress::Parser).to receive(:parse).with("draft.markdown").and_return(build(:entry, draft: true))
    allow(Simpress::Parser).to receive(:parse).with("entry1.markdown").and_return(entry1)
    allow(Simpress::Parser).to receive(:parse).with("entry2.markdown").and_return(entry2)
    allow(Simpress::Plugin).to receive(:process)
    allow(Simpress::Generator::Pipeline).to receive(:generate)
    allow(Simpress::Theme).to receive(:clear)
  end

  describe ".generate" do
    it "generates the site from published entries" do
      described_class.generate

      expect(Simpress::Plugin).to have_received(:process).with([entry2, entry1]).ordered
      expect(Simpress::Generator::Pipeline).to have_received(:generate).ordered
      expect(Simpress::Theme).to have_received(:clear).ordered
      expect(Simpress::Generator::Pipeline).to have_received(:generate).with([entry2, entry1])
      expect(Dir).to have_received(:glob).with("**/*.{markdown,md}", base: "source")
    end
  end

  describe ".build_entry_relations!" do
    context "when all entries are indexed" do
      let(:entry_a) do
        build(:entry, permalink: "/entry-a.html")
      end

      let(:entry_b) do
        build(:entry, permalink: "/entry-b.html")
      end

      let(:entry_c) do
        build(:entry, permalink: "/entry-c.html")
      end

      it "sets prev and next" do
        described_class.send(:build_entry_relations!, [entry_a, entry_b, entry_c])

        expect(entry_a).to have_attributes(prev: have_attributes(permalink: "/entry-b.html"), next: nil)
        expect(entry_b).to have_attributes(
          prev: have_attributes(permalink: "/entry-c.html"),
          next: have_attributes(permalink: "/entry-a.html")
        )
        expect(entry_c).to have_attributes(prev: nil, next: have_attributes(permalink: "/entry-b.html"))
      end
    end

    context "when an entry has index false" do
      let(:newer) do
        build(:entry, permalink: "/newer.html")
      end

      let(:hidden) do
        build(:entry, permalink: "/hidden.html", index: false)
      end

      let(:older) do
        build(:entry, permalink: "/older.html")
      end

      it "skips the entry" do
        described_class.send(:build_entry_relations!, [newer, hidden, older])

        expect(newer).to have_attributes(prev: have_attributes(permalink: "/older.html"))
        expect(older).to have_attributes(next: have_attributes(permalink: "/newer.html"))
        expect(hidden).to have_attributes(prev: nil, next: nil)
      end
    end
  end
end
