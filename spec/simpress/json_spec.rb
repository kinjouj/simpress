# frozen_string_literal: true

require "simpress/json"

describe Simpress::JSON do
  describe ".load_file" do
    before do
      allow(Oj).to receive(:load_file)
    end

    it "loads a file" do
      described_class.load_file("test.json", symbolize_names: true)

      expect(Oj).to have_received(:load_file).with("test.json", symbolize_names: true)
    end
  end

  describe ".load" do
    before do
      allow(Oj).to receive(:load)
    end

    it "loads a string" do
      described_class.load('{"a":1}', mode: :strict)

      expect(Oj).to have_received(:load).with('{"a":1}', mode: :strict)
    end
  end

  describe ".dump" do
    context "when options are given" do
      before do
        allow(Oj).to receive(:dump)
      end

      it "converts to a JSON string" do
        described_class.dump({ a: 1 }, indent: 2)

        expect(Oj).to have_received(:dump).with({ a: 1 }, indent: 2)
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
    before do
      allow(Oj).to receive(:dump)
    end

    it "converts to escaped JSON" do
      described_class.encode({ html: "<script>" })

      expect(Oj).to have_received(:dump).with({ html: "<script>" }, mode: :rails, escape_mode: :xss_safe)
    end
  end
end
