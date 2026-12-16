# frozen_string_literal: true

require "simpress/entry"
require "simpress/generator/pipeline/archive/monthly_index"

describe Simpress::Generator::Pipeline::Archive::MonthlyIndex do
  let(:entry) do
    build(:entry)
  end

  let(:archives) do
    { [2026, 1] => [entry] }
  end

  before do
    allow(Simpress::Config).to receive(:logging).and_return(true)
  end

  after do
    Simpress::Logger.clear
  end

  describe ".generate_html" do
    before do
      allow(Simpress::Theme).to receive(:render).and_return("<html>content</html>")
      allow(Simpress::Writer).to receive(:write) {|file, _data, &block| block.call(File.join("public", file)) }
    end

    it "outputs /archives/2026/01/index.html" do
      expect { described_class.generate_html(archives) }.to output(%r{\[MONTHLY_INDEX\]: public/archives/2026/01/index\.html}).to_stdout
      expect(Simpress::Theme).to have_received(:render).with(
        "index",
        {
          key: "2026/1",
          entries: [entry],
          paginator: have_attributes(page: 1, maxpage: 1, prefix: "/archives/2026/01")
        }
      )
      expect(Simpress::Writer).to have_received(:write).with("/archives/2026/01/index.html", "<html>content</html>")
    end
  end

  describe ".generate_json" do
    before do
      allow(Simpress::Writer).to receive(:write) {|file, _data, &block| block.call(File.join("public", file)) }
    end

    it "outputs /archives/2026/01/1.json" do
      expect { described_class.generate_json(archives) }.to output(%r{\[MONTHLY_INDEX\]: public/archives/2026/01/1\.json}).to_stdout
      expect(Simpress::Writer).to have_received(:write) do |path, json|
        expect(path).to eq "/archives/2026/01/1.json"

        data = Simpress::JSON.load(json)
        expect(data["total_pages"]).to eq 1
        expect(data["entries"].map {|e| e["permalink"] }).to eq [entry.permalink]
        expect(data["entries"].first.keys).to match_array(described_class::DATA_JSON_KEYS.map(&:to_s))
      end
    end
  end
end
