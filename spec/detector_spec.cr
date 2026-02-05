require "spec"
require "../src/trad2simp"

describe Trad2Simp::Detector do
  describe ".detect_variant" do
    it "detects Hong Kong text by Cantonese markers" do
      hk_text = "佢哋係唔係喺度睇緊電視？點解佢唔嚟？"
      Trad2Simp.detect_variant(hk_text).should eq(Trad2Simp::Detector::Variant::HongKong)
    end

    it "detects Taiwan text by daily life markers" do
      tw_text = "我今天搭捷運去買便當和泡麵，回家用網路看影片"
      Trad2Simp.detect_variant(tw_text).should eq(Trad2Simp::Detector::Variant::Taiwan)
    end

    it "detects Taiwan text by tech terms" do
      tw_text = "螢幕顯示訊息，需要列印出來改設定"
      Trad2Simp.detect_variant(tw_text).should eq(Trad2Simp::Detector::Variant::Taiwan)
    end

    it "detects Mainland-in-Trad by vocabulary" do
      cn_trad = "這個視頻在網絡上很火，學霸都在看"
      Trad2Simp.detect_variant(cn_trad).should eq(Trad2Simp::Detector::Variant::MainlandInTrad)
    end

    it "detects Mainland-in-Trad by bad conversion artifacts" do
      bad_conv = "以后我們要斗争到底"
      Trad2Simp.detect_variant(bad_conv).should eq(Trad2Simp::Detector::Variant::MainlandInTrad)
    end

    it "returns Unknown for neutral text" do
      neutral = "今天天氣很好"
      Trad2Simp.detect_variant(neutral).should eq(Trad2Simp::Detector::Variant::Unknown)
    end
  end

  describe ".detect_profile" do
    it "returns :hk2s for Hong Kong text" do
      Trad2Simp.detect_profile("佢係唔係喺度").should eq(:hk2s)
    end

    it "returns :tw2sp for Taiwan text" do
      Trad2Simp.detect_profile("搭捷運買便當").should eq(:tw2sp)
    end

    it "returns :t2s for Mainland-in-Trad text" do
      Trad2Simp.detect_profile("方便面和視頻").should eq(:t2s)
    end

    it "returns :t2s for Unknown text" do
      Trad2Simp.detect_profile("普通文字").should eq(:t2s)
    end
  end

  describe ".convert (auto-detect)" do
    it "auto-converts Taiwan text using tw2sp" do
      tw_text = "我用滑鼠在螢幕上看影片"
      # Should convert TW idioms: 滑鼠→鼠标, 螢幕→屏幕, 影片→视频
      result = Trad2Simp.convert(tw_text)
      result.should eq("我用鼠标在屏幕上看视频")
    end

    it "auto-converts Mainland-in-Trad using t2s" do
      cn_trad = "視頻網絡"
      result = Trad2Simp.convert(cn_trad)
      result.should eq("视频网络")
    end

    it "accepts sample text for detection" do
      # Use Taiwan sample to detect, then convert different text
      sample = "捷運便當螢幕"
      text = "軟體"
      result = Trad2Simp.convert(text, sample)
      result.should eq("软件") # tw2sp converts 軟體→软件
    end
  end
end
