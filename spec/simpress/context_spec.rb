# frozen_string_literal: true

require "simpress/context"

describe Simpress::Context do
  after do
    described_class.clear
  end

  describe ".[]=" do
    it "sets a value" do
      expect { described_class[:test_key] = "value" }.to change(described_class, :to_h).to({ test_key: "value" })
    end
  end

  describe ".[]" do
    it "returns the value" do
      described_class[:key] = "val"
      expect(described_class[:key]).to eq "val"
    end

    context "when the key doesn't exist" do
      it "raises KeyError" do
        expect { described_class[:missing] }.to raise_error(KeyError, "key not found: missing")
      end
    end
  end

  describe ".update" do
    it "merges the data" do
      expect { described_class.update(a: 1, b: 2) }.to change(described_class, :to_h).to({ a: 1, b: 2 })
    end
  end

  describe ".to_h" do
    it "returns a hash" do
      described_class[:key] = "val"
      expect(described_class.to_h).to eq({ key: "val" })
    end
  end

  describe ".clear" do
    it "clears the data" do
      described_class[:key] = "val"
      expect { described_class.clear }.to change(described_class, :to_h).from({ key: "val" }).to({})
    end
  end
end
