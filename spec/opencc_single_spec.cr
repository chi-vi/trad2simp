require "spec"
require "../src/trad2simp"

# OpenCC official test cases for single character/basic conversion modes
# Source: https://github.com/BYVoid/OpenCC/blob/master/test/testcases/testcases.json
describe "OpenCC Single Conversion Tests" do
  describe "t2s (Traditional → Simplified)" do
    it "case_042: long text conversion" do
      input = "曾經有一份真誠的愛情放在我面前，我沒有珍惜，等我失去的時候我才後悔莫及。人事間最痛苦的事莫過於此。如果上天能夠給我一個再來一次得機會，我會對那個女孩子說三個字，我愛你。如果非要在這份愛上加個期限，我希望是，一萬年。"
      expected = "曾经有一份真诚的爱情放在我面前，我没有珍惜，等我失去的时候我才后悔莫及。人事间最痛苦的事莫过于此。如果上天能够给我一个再来一次得机会，我会对那个女孩子说三个字，我爱你。如果非要在这份爱上加个期限，我希望是，一万年。"
      Trad2Simp.t2s(input).should eq(expected)
    end

    it "case_043: 二噁英 special character" do
      Trad2Simp.t2s("二噁英").should eq("二𫫇英")
    end

    it "ByVoid_OpenCC_Issue714: 程式 conversion" do
      Trad2Simp.t2s("寫一個解算器程式來解決方程式").should eq("写一个解算器程式来解决方程式")
    end

    it "nVidia_naming_t2s: 輝達 → 辉达" do
      Trad2Simp.t2s("輝達").should eq("辉达")
    end

    it "medical_terms_tw_tw2sp: medical terms" do
      Trad2Simp.t2s("攝護腺、憂鬱症、胰臟的醫學術語").should eq("摄护腺、忧郁症、胰脏的医学术语")
    end

    it "variants_tw_tw2sp: variant terms" do
      Trad2Simp.t2s("社群 索羅門群島 核取方塊 核取按鈕").should eq("社群 索罗门群岛 核取方块 核取按钮")
    end
  end

  describe "hk2s (Hong Kong Traditional → Simplified)" do
    it "case_001: 虛偽歎息" do
      Trad2Simp.hk2s("虛偽歎息").should eq("虚伪叹息")
    end

    it "case_002: 潮濕灶台" do
      Trad2Simp.hk2s("潮濕灶台").should eq("潮湿灶台")
    end

    it "case_003: 讚歎沙河涌洶湧的波浪" do
      Trad2Simp.hk2s("讚歎沙河涌洶湧的波浪").should eq("赞叹沙河涌汹涌的波浪")
    end

    it "nVidia_naming_t2s: 輝達 → 辉达" do
      Trad2Simp.hk2s("輝達").should eq("辉达")
    end
  end

  describe "tw2s (Taiwan Traditional → Simplified)" do
    it "case_044: Taiwan variants with 著 character" do
      Trad2Simp.tw2s("著裝著作汙染虛偽發洩稜柱群眾裡面").should eq("着装著作污染虚伪发泄棱柱群众里面")
    end

    it "ByVoid_OpenCC_Issue950_AlgorithmConversionRev: 演算法 unchanged" do
      Trad2Simp.tw2s("演算法").should eq("演算法")
    end

    it "nVidia_naming_t2s: 輝達 → 辉达" do
      Trad2Simp.tw2s("輝達").should eq("辉达")
    end

    it "medical_terms_tw_tw2sp: medical terms" do
      Trad2Simp.tw2s("攝護腺、憂鬱症、胰臟的醫學術語").should eq("摄护腺、忧郁症、胰脏的医学术语")
    end

    it "variants_tw_tw2sp: variant terms" do
      Trad2Simp.tw2s("社群 索羅門群島 核取方塊 核取按鈕").should eq("社群 索罗门群岛 核取方块 核取按钮")
    end
  end
end
