require "spec"
require "../src/trad2simp"

describe Trad2Simp do
  describe ".t2s" do
    it "converts single traditional character to simplified" do
      Trad2Simp.t2s("國").should eq("国")
    end

    it "converts multiple traditional characters" do
      Trad2Simp.t2s("開放中文轉換").should eq("开放中文转换")
    end

    it "preserves ASCII text unchanged" do
      Trad2Simp.t2s("Hello World").should eq("Hello World")
    end

    it "handles mixed Chinese and ASCII" do
      Trad2Simp.t2s("2024年開放").should eq("2024年开放")
    end

    it "handles empty string" do
      Trad2Simp.t2s("").should eq("")
    end

    it "preserves simplified characters unchanged" do
      Trad2Simp.t2s("简体中文").should eq("简体中文")
    end

    # Phrase precedence test - 乾坤 should use phrase mapping
    it "prioritizes phrase mappings over character mappings" do
      # 乾坤 (qiankun, heaven and earth) should stay as 乾坤
      # not become 干坤 (character-by-character would convert 乾→干)
      Trad2Simp.t2s("乾坤").should eq("乾坤")
    end

    it "converts 乾 to 干 when not in fixed phrase" do
      # 乾燥 (dry) should become 干燥
      Trad2Simp.t2s("乾燥").should eq("干燥")
    end
  end

  describe ".tw2s" do
    it "converts Taiwan traditional to simplified" do
      Trad2Simp.tw2s("臺灣").should eq("台湾")
    end

    it "converts common Taiwan text" do
      Trad2Simp.tw2s("開放中文轉換").should eq("开放中文转换")
    end
  end

  describe ".hk2s" do
    it "converts Hong Kong traditional to simplified" do
      Trad2Simp.hk2s("開放中文轉換").should eq("开放中文转换")
    end
  end

  describe Trad2Simp::Dictionary do
    it "loads dictionary from content" do
      content = "國\t国\n開\t开\n"
      dict = Trad2Simp::Dictionary.load(content)

      # Test lookup
      result = dict.lookup("國家", 0)
      result.should_not be_nil
      result.not_nil![0].should eq("国")
      result.not_nil![1].should eq(1)
    end

    it "skips comment lines" do
      content = "# This is a comment\n國\t国\n"
      dict = Trad2Simp::Dictionary.load(content)

      result = dict.lookup("國", 0)
      result.should_not be_nil
      result.not_nil![0].should eq("国")
    end

    it "takes first value when multiple are provided" do
      content = "於\t于 於\n"
      dict = Trad2Simp::Dictionary.load(content)

      result = dict.lookup("於", 0)
      result.should_not be_nil
      result.not_nil![0].should eq("于")
    end

    it "returns longest match" do
      content = "國\t国\n國家\t国家\n"
      dict = Trad2Simp::Dictionary.load(content)

      result = dict.lookup("國家大事", 0)
      result.should_not be_nil
      result.not_nil![0].should eq("国家")
      result.not_nil![1].should eq(2)
    end
  end

  describe Trad2Simp::Converter do
    it "converts text using maximum forward matching" do
      content = "國\t国\n家\t家\n國家\t国家\n"
      dict = Trad2Simp::Dictionary.load(content)
      converter = Trad2Simp::Converter.new(dict)

      # Should match 國家 as phrase, not 國 + 家
      converter.convert("國家").should eq("国家")
    end

    it "passes through unmatched characters" do
      content = "國\t国\n"
      dict = Trad2Simp::Dictionary.load(content)
      converter = Trad2Simp::Converter.new(dict)

      converter.convert("國abc").should eq("国abc")
    end
  end
end
