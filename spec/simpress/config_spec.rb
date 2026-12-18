# frozen_string_literal: true

require "simpress/config"

describe Simpress::Config do
  let(:taxonomies) do
    { aliases: { categories: { Ruby: "ruby" } } }
  end

  before do
    allow(Psych).to receive(:load_file).with(described_class::CONFIG_FILE, any_args).and_return(
      { default: { mode: "html", host: "https://example.com", logging: true, paginate: 10, plugins: ["test_plugin"] } }
    )
    allow(File).to receive(:exist?).with(described_class::TAXONOMIES_FILE).and_return(true)
    allow(Psych).to receive(:load_file).with(described_class::TAXONOMIES_FILE, any_args).and_return(taxonomies)
    described_class.clear
  end

  describe ".instance" do
    it "loads the config file" do
      config = described_class.instance
      expect(config).to have_attributes(
        mode: "html",
        host: "https://example.com",
        logging: true,
        paginate: 10,
        plugins: ["test_plugin"],
        taxonomies: taxonomies
      )
    end

    context "when settings are omitted" do
      before do
        allow(Psych).to receive(:load_file).with(described_class::CONFIG_FILE, any_args).and_return(
          { default: { host: "https://example.com" } }
        )
      end

      it "returns the default values" do
        config = described_class.instance
        expect(config).to have_attributes(mode: "html", host: "https://example.com", logging: false, paginate: 10, plugins: [])
      end
    end
  end

  describe ".clear" do
    it "returns a new instance" do
      expect { described_class.clear }.to change(described_class, :instance)
    end
  end

  describe "#taxonomies" do
    context "when taxonomies.yaml doesn't exist" do
      before do
        allow(File).to receive(:exist?).with(described_class::TAXONOMIES_FILE).and_return(false)
      end

      it "returns an empty hash" do
        expect(described_class.instance.taxonomies).to eq({})
      end
    end

    context "when taxonomies.yaml is empty" do
      before do
        allow(Psych).to receive(:load_file).with(described_class::TAXONOMIES_FILE, any_args).and_return(nil)
      end

      it "returns an empty hash" do
        expect(described_class.instance.taxonomies).to eq({})
      end
    end
  end
end
