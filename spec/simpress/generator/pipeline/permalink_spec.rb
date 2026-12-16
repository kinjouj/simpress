# frozen_string_literal: true

require "simpress/entry"
require "simpress/generator/pipeline/permalink"

describe Simpress::Generator::Pipeline::Permalink do
  let(:entry) do
    build(:entry, title: "My Entry", permalink: "my-entry", layout: "page", date: Time.new(2026, 1, 1))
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
      allow(File).to receive(:utime)
    end

    it "outputs the HTML and sets its mtime" do
      expect { described_class.generate_html(entry) }.to output(%r{\[PAGE\]: My Entry public/my-entry\.html}).to_stdout
      expect(Simpress::Theme).to have_received(:render).with("page", key: entry.title, entry: entry)
      expect(Simpress::Writer).to have_received(:write).with("my-entry.html", "<html>content</html>")
      expect(File).to have_received(:utime).with(entry.lastmod, entry.lastmod, "public/my-entry.html")
    end
  end

  describe ".generate_json" do
    before do
      allow(Simpress::Writer).to receive(:write) {|file, _data, &block| block.call(File.join("public", file)) }
    end

    it "outputs the entry JSON" do
      expect { described_class.generate_json(entry) }.to output(%r{\[PAGE\]: My Entry public/my-entry\.json}).to_stdout
      expect(Simpress::Writer).to have_received(:write) do |path, json|
        expect(path).to eq "my-entry.json"

        data = Simpress::JSON.load(json)
        expect(data["title"]).to eq "My Entry"
        expect(data["permalink"]).to eq "my-entry"
      end
    end
  end
end
