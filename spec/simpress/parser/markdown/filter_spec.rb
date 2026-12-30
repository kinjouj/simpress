# frozen_string_literal: true

require "simpress/parser/markdown/filter"

describe Simpress::Parser::Markdown::Filter do
  after do
    Simpress::Parser::Markdown::Filter.clear # rubocop:disable RSpec/DescribedClass
  end

  describe ".apply_preprocess" do
    it "returns the filtered string" do
      filter1 = Class.new(Simpress::Parser::Markdown::Filter::Base) do
        def self.preprocess(data)
          "#{data} + Filter1"
        end
      end

      filter2 = Class.new(Simpress::Parser::Markdown::Filter::Base) do
        def self.preprocess(data)
          "#{data} + Filter2"
        end
      end

      described_class.registered_filters << filter1 << filter2

      expect(described_class.apply_preprocess("Base")).to eq "Base + Filter1 + Filter2"
    end

    context "when a filter returns a non-string value" do
      it "returns the original string" do
        filter = Class.new(Simpress::Parser::Markdown::Filter::Base) do
          def self.preprocess(_data)
            {}
          end
        end

        described_class.registered_filters << filter

        expect(described_class.apply_preprocess("Original")).to eq "Original"
      end
    end
  end

  describe ".apply_postprocess" do
    it "returns the filtered string" do
      filter1 = Class.new(Simpress::Parser::Markdown::Filter::Base) do
        def self.postprocess(data)
          "#{data} + Filter1"
        end
      end

      filter2 = Class.new(Simpress::Parser::Markdown::Filter::Base) do
        def self.postprocess(_data)
          nil
        end
      end

      described_class.registered_filters << filter1 << filter2

      expect(described_class.apply_postprocess("Base")).to eq "Base + Filter1"
    end
  end

  describe ".clear" do
    it "clears the registered filters" do
      filter = Class.new(Simpress::Parser::Markdown::Filter::Base)

      described_class.registered_filters << filter

      expect { described_class.clear }.to change { described_class.registered_filters.to_a }.from([filter]).to([])
    end
  end

  describe Simpress::Parser::Markdown::Filter::Base do
    describe ".preprocess" do
      it "returns the data as is" do
        filter = Class.new(described_class)
        expect(filter.preprocess("Base")).to eq "Base"
      end
    end

    describe ".postprocess" do
      it "returns the data as is" do
        filter = Class.new(described_class)
        expect(filter.postprocess("Base")).to eq "Base"
      end
    end
  end
end
