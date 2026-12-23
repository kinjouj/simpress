# frozen_string_literal: true

require "simpress/plugin/custom_renderer"

describe Simpress::Plugin::CustomRenderer do
  let(:renderer) do
    Object.new.extend(described_class)
  end

  describe "#table_cell" do
    it "returns a td" do
      result = renderer.table_cell("1", nil, false)
      expect(result).to eq "<td>1</td>\n"
    end

    context "when the cell is a header" do
      it "returns a th" do
        result = renderer.table_cell("1", nil, true)
        expect(result).to eq "<th>1</th>\n"
      end
    end

    context "when alignment is left" do
      it "returns a nowrap td" do
        result = renderer.table_cell("1", :left, false)
        expect(result).to eq %(<td class="nowrap">1</td>\n)
      end
    end

    context "when alignment is center" do
      it "returns a td with text-align" do
        result = renderer.table_cell("1", :center, false)
        expect(result).to eq %(<td style="text-align: center">1</td>\n)
      end
    end

    context "when alignment is right" do
      it "returns a td with text-align" do
        result = renderer.table_cell("1", :right, false)
        expect(result).to eq %(<td style="text-align: right">1</td>\n)
      end
    end
  end
end
