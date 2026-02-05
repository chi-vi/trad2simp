require "spec"
require "../src/trad2simp"

# OpenCC official test cases for phrase conversion mode (tw2sp)
# tw2sp: Taiwan Traditional → Simplified with Mainland Chinese idioms
# Source: https://github.com/BYVoid/OpenCC/blob/master/test/testcases/testcases.json
describe "OpenCC Phrase Conversion Tests (tw2sp)" do
  describe "tw2sp (Taiwan Traditional → Simplified with Mainland idioms)" do
    it "case_045: computer terms - 滑鼠/矽/二極體/游標/解析度" do
      input = "滑鼠裡面的矽二極體壞了，導致游標解析度降低。"
      expected = "鼠标里面的硅二极管坏了，导致光标分辨率降低。"
      Trad2Simp.tw2sp(input).should eq(expected)
    end

    it "case_046: country names and tech terms - 寮國/伺服器/硬碟/網際網路/演算法/軟體/非同步" do
      input = "我們在寮國的伺服器的硬碟需要使用網際網路演算法軟體解決非同步的問題。"
      expected = "我们在老挝的服务器的硬盘需要使用互联网算法软件解决异步的问题。"
      Trad2Simp.tw2sp(input).should eq(expected)
    end

    it "case_047: 睡著 context" do
      Trad2Simp.tw2sp("為什麼你在床裡面睡著？").should eq("为什么你在床里面睡着？")
    end

    it "case_048: 滑鼠/點選/正規表示式" do
      Trad2Simp.tw2sp("用滑鼠點選正規表示式").should eq("用鼠标点击正则表达式")
    end

    it "case_049: country name 帛琉 → 帕劳" do
      Trad2Simp.tw2sp("KB大橋也被視為帛琉人的後花園").should eq("KB大桥也被视为帕劳人的后花园")
    end

    it "case_050: 軟體/軟體動物/資料庫 disambiguation" do
      # 軟體 (software) → 软件, but 軟體動物 (mollusc) stays as 软体动物
      Trad2Simp.tw2sp("這個軟體裡有一套軟體動物的資料庫").should eq("这个软件里有一套软体动物的数据库")
    end

    it "ByVoid_OpenCC_Issue714: 程式 → 程序" do
      Trad2Simp.tw2sp("寫一個解算器程式來解決方程式").should eq("写一个解算器程序来解决方程式")
    end

    it "ByVoid_OpenCC_Issue950_AlgorithmConversionRev: 演算法 → 算法" do
      Trad2Simp.tw2sp("演算法").should eq("算法")
    end

    it "ByVoid_OpenCC_Issue950_AlgorithmConversion: 算法 unchanged" do
      # tw2sp should keep 算法 as 算法 (it's already simplified)
      Trad2Simp.tw2sp("算法").should eq("算法")
    end

    it "nVidia_naming_t2s: 輝達 → 英伟达" do
      Trad2Simp.tw2sp("輝達").should eq("英伟达")
    end

    it "medical_terms_tw_tw2sp: Taiwan medical terms → Mainland terms" do
      input = "攝護腺、憂鬱症、胰臟的醫學術語"
      expected = "前列腺、抑郁症、胰腺的医学术语"
      Trad2Simp.tw2sp(input).should eq(expected)
    end

    it "variants_tw_tw2sp: Taiwan variant terms → Mainland terms" do
      input = "社群 索羅門群島 核取方塊 核取按鈕"
      expected = "社区 所罗门群岛 复选框 复选按钮"
      Trad2Simp.tw2sp(input).should eq(expected)
    end
  end
end
