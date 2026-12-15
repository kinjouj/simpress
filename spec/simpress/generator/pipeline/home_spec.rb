# frozen_string_literal: true

require "simpress/entry"
require "simpress/generator/pipeline/home"

describe Simpress::Generator::Pipeline::Home do
  before do
    allow(Simpress::Config).to receive(:logging).and_return(true)
  end

  after do
    Simpress::Logger.clear
  end

  describe ".generate_html" do
    before do
      allow(Simpress::Theme).to receive(:render).and_return("<html>content</html>")
      allow(Simpress::Writer).to receive(:write).and_yield("public/index.html")
    end

    it "outputs /index.html" do
      entries = [build(:entry)]

      expect { described_class.generate_html(entries) }.to output(%r{\[BUILD HOME\]: public/index\.html}).to_stdout
      expect(Simpress::Theme).to have_received(:render).with(
        "home",
        { entries: entries, paginator: have_attributes(page: 1, maxpage: 1) }
      )
      expect(Simpress::Writer).to have_received(:write).with("/index.html", "<html>content</html>")
    end

    context "when entries exceed paginate" do
      before do
        allow(Simpress::Config).to receive(:paginate).and_return(1)
      end

      it "renders the latest entries with a next page" do
        entries = [build(:entry), build(:entry)]

        expect { described_class.generate_html(entries) }.to output(/BUILD HOME/).to_stdout
        expect(Simpress::Theme).to have_received(:render).with(
          "home",
          { entries: [entries.first], paginator: have_attributes(page: 1, maxpage: 2) }
        )
      end
    end

    context "when there are no entries" do
      it "renders without a paginator" do
        expect { described_class.generate_html([]) }.to output(/BUILD HOME/).to_stdout
        expect(Simpress::Theme).to have_received(:render).with("home", { entries: [], paginator: nil })
      end
    end
  end

  describe ".generate_json" do
    before do
      allow(Simpress::Writer).to receive(:write)
    end

    it "outputs nothing" do
      described_class.generate_json([])

      expect(Simpress::Writer).not_to have_received(:write)
    end
  end
end
