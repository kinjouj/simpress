# frozen_string_literal: true

require "simpress/taxonomy"
require "simpress/plugin/similarity"

describe Simpress::Plugin::Similarity do
  before do
    allow(File).to receive(:exist?).and_return(false)
    allow(File).to receive(:binwrite)
    allow(Simpress::Config).to receive(:taxonomies).and_return({})
  end

  after do
    Simpress::Taxonomy.clear
  end

  let(:markdown1) do
    <<~MARKDOWN
      ## 浅草寺
      浅草寺は東京の有名寺院です。
      ## 東京タワー
      東京タワーも観光名所です。
    MARKDOWN
  end

  let(:markdown2) do
    <<~MARKDOWN
      ## 材料
      鶏肉, 玉ねぎ, にんじん
      ## 作り方
      1. 切る
      2. 炒める
      3. 煮る
    MARKDOWN
  end

  let(:markdown3) do
    <<~MARKDOWN
      ## 浅草寺
      浅草寺は有名な観光スポットです。
      ## 上野公園
      上野公園も東京の名所です。
    MARKDOWN
  end

  let(:markdown4) do
    <<~MARKDOWN
      ## 材料
      鶏肉, 玉ねぎ, ...
      ## 作り方
      1. 切る
      2. 炒める
      3. 煮る
    MARKDOWN
  end

  let(:markdown5) do
    <<~MARKDOWN
      ## 麺を茹でる
      ## 麺を冷やす
      ## 麺に和風ドレッシングをかける
      ## 食べる
      ## 終わり
    MARKDOWN
  end

  let(:entries) do
    [
      build(
        :entry,
        id: "entry_001",
        title: "東京観光案内",
        permalink: "/entries/tokyo_travel_intro",
        categories: ["旅行"],
        cover: "/images/no_image.png",
        markdown: markdown1
      ),
      build(
        :entry,
        id: "entry_002",
        title: "家庭料理簡単レシピ",
        permalink: "/entries/home_cooking",
        categories: ["料理"],
        cover: "/images/no_image.png",
        markdown: markdown2
      ),
      build(
        :entry,
        id: "entry_003",
        title: "東京観光ガイド",
        permalink: "/entries/tokyo_travel_guide",
        categories: ["旅行"],
        cover: "/images/no_image.png",
        markdown: markdown3
      ),
      build(
        :entry,
        id: "entry_004",
        title: "料理レシピ: カレー",
        permalink: "/entries/curry_recipe",
        categories: ["料理"],
        cover: "/images/no_image.png",
        markdown: markdown4
      ),
      build(
        :entry,
        id: "entry_005",
        title: "料理レシピ: かんたんパスタ",
        permalink: "/entries/pasta_recipe",
        categories: ["料理"],
        cover: "/images/no_image.png",
        markdown: markdown5
      )
    ]
  end

  describe ".run" do
    it "sets similar entries" do
      described_class.run(entries)

      expect(entries[0]).to respond_to(:similarities)
      expect(entries[0]).to have_attributes(
        similarities: [have_attributes(id: "entry_003", cover: "/images/no_image.png")]
      )

      expect(entries[1]).to respond_to(:similarities)
      expect(entries[1]).to have_attributes(
        similarities: contain_exactly(have_attributes(id: "entry_004"), have_attributes(id: "entry_005"))
      )

      expect(entries[2]).to respond_to(:similarities)
      expect(entries[2]).to have_attributes(
        similarities: [have_attributes(id: "entry_001")]
      )

      expect(entries[3]).to respond_to(:similarities)
      expect(entries[3]).to have_attributes(
        similarities: contain_exactly(have_attributes(id: "entry_002"), have_attributes(id: "entry_005"))
      )

      expect(entries[4]).to respond_to(:similarities)
      expect(entries[4]).to have_attributes(
        similarities: contain_exactly(have_attributes(id: "entry_004"), have_attributes(id: "entry_002"))
      )
    end

    context "when index false entries included" do
      let(:hidden) do
        build(
          :entry,
          id: "hidden",
          title: entries[0].title,
          markdown: entries[0].markdown,
          permalink: "/hidden.html",
          index: false
        )
      end

      it "excludes them" do
        all = [hidden, *entries]
        described_class.run(all)

        expect(all[1]).to have_attributes(similarities: [have_attributes(id: "entry_003")])
      end
    end

    context "when nothing is similar" do
      before do
        indexer = Simpress::Plugin::Similarity::Indexer.new(entries)
        allow(indexer).to receive(:each_similarity) {|&block| entries.size.times {|i| block.call([], i) } }
        allow(Simpress::Plugin::Similarity::Indexer).to receive(:new).and_return(indexer)
      end

      it "leaves similarities empty" do
        described_class.run(entries)

        expect(entries).to all(have_attributes(similarities: be_empty))
      end
    end
  end

  describe Simpress::Plugin::Similarity::EntryWithSimilarities do
    let(:entry) do
      described_class.new(build(:entry), [build(:entry, id: "similar").to_link])
    end

    describe "#to_h" do
      context "when keys include content" do
        it "includes similarities" do
          expect(entry.to_h(keys: [:title, :content])).to include(similarities: [have_attributes(id: "similar")])
        end
      end

      context "when keys don't include content" do
        it "doesn't include similarities" do
          expect(entry.to_h(keys: [:title])).not_to include(:similarities)
        end
      end
    end
  end

  describe Simpress::Plugin::Similarity::Indexer::Cache do
    before do
      described_class.clear
    end

    after do
      described_class.clear
    end

    describe ".load" do
      context "when the cache file is broken" do
        before do
          allow(File).to receive(:exist?).and_return(true)
          allow(File).to receive(:binread).and_return("\xC1".b)
        end

        it "returns the computed value" do
          result = described_class.load("key") { "value" }
          expect(File).to have_received(:exist?).with("similarity.cache")
          expect(File).to have_received(:binread).with("similarity.cache")
          expect(result).to eq "value"
        end
      end
    end
  end
end
