# frozen_string_literal: true

require "simpress/entry"
require "simpress/plugin/monthly_archives"

describe Simpress::Plugin::MonthlyArchives do
  let(:entries) do
    [Time.new(2026, 4, 1), Time.new(2026, 1, 5), Time.new(2026, 1, 9), Time.new(2025, 3, 1)].map {|date| build(:entry, date: date) }
  end

  before do
    allow(Simpress::Writer).to receive(:write)
    allow(Simpress::Theme).to receive(:render_partial).and_return("rendered")
  end

  after do
    Simpress::Context.clear
  end

  describe ".run" do
    context "when mode is html" do
      before do
        allow(Simpress::Config).to receive(:mode).and_return("html")
      end

      it "binds the rendered monthly counts" do
        expect { described_class.run(entries) }.to change(Simpress::Context, :to_h).to({ monthly_archives_content: "rendered" })
        expect(Simpress::Theme).to have_received(:render_partial).with("monthly_archives", { archives: { 2026 => { 1 => 2, 4 => 1 }, 2025 => { 3 => 1 } } })
      end

      context "when an entry has index false" do
        let(:hidden) do
          build(:entry, date: Time.new(2024, 5, 1), index: false)
        end

        it "excludes the entry" do
          described_class.run([*entries, hidden])

          expect(Simpress::Theme).to have_received(:render_partial).with("monthly_archives", { archives: { 2026 => { 1 => 2, 4 => 1 }, 2025 => { 3 => 1 } } })
        end
      end
    end

    context "when mode is json" do
      before do
        allow(Simpress::Config).to receive(:mode).and_return("json")
      end

      it "outputs monthly_archives.json" do
        described_class.run(entries)

        expect(Simpress::Writer).to have_received(:write) do |path, json|
          expect(path).to eq "monthly_archives.json"
          expect(Simpress::JSON.load(json)).to eq({ "2026" => { "1" => 2, "4" => 1 }, "2025" => { "3" => 1 } })
        end
      end
    end

    context "when mode is unknown" do
      before do
        allow(Simpress::Config).to receive(:mode).and_return("xml")
      end

      it "raises an error" do
        expect { described_class.run(entries) }.to raise_error("Unknown mode: xml")
      end
    end
  end
end
