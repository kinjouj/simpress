# frozen_string_literal: true

require "simpress/json"

describe Simpress::JSON do
  describe ".load_file" do
    before do
      allow(File).to receive(:read).with("test.json").and_return('{"a":1}')
    end

    it "loads a file" do
      expect(described_class.load_file("test.json", symbol_keys: true)).to eq({ a: 1 })
    end
  end

  describe ".load" do
    it "loads a string" do
      expect(described_class.load('{"a":1}', symbol_keys: true)).to eq({ a: 1 })
    end
  end

  describe ".dump" do
    context "when options are given" do
      it "converts to a JSON string" do
        expect(described_class.dump({ a: nil }, omit_nil: true)).to eq "{}"
      end
    end

    context "when the object contains a Time" do
      it "returns the time as an ISO 8601 string" do
        result = described_class.dump({ date: Time.new(2026, 2, 1, 5, 0, 0, "+09:00") })
        expect(result).to eq '{"date":"2026-02-01T05:00:00+09:00"}'
      end
    end
  end

  describe ".encode" do
    it "converts to escaped JSON" do
      result = described_class.encode({ html: "<script>" })
      expect(result).to eq '{"html":"\u003cscript\u003e"}'
    end
  end
end
