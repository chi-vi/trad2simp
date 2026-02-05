# Automatic detection of Traditional Chinese text variant
# Determines whether to use tw2s, hk2s, or t2s based on vocabulary markers
module Trad2Simp::Detector
  # Text regional variants
  enum Variant
    Taiwan         # Taiwan Traditional Chinese
    HongKong       # Hong Kong Traditional Chinese (Cantonese)
    MainlandInTrad # Mainland content converted to Traditional
    Unknown        # Cannot determine
  end

  # Hong Kong (Cantonese) markers - common in HK novels/dialogue
  HK_MARKERS = [
    "嘅", "佢", "係", "唔", "睇", "咗", "喺", "嚟", "乜", "嘢",
    "點解", "找數", "老細",
  ]

  # Taiwan markers - daily life and tech terms
  TW_MARKERS = [
    # Pronouns
    "妳", # Female 'You' (common in TW romance/novels)

    # Daily Life
    "便當",  # Bento (CN: 盒飯)
    "泡麵",  # Instant noodles (CN: 方便面)
    "腳踏車", # Bicycle (CN: 自行車)
    "公車",  # Bus (CN: 公交車)
    "捷運",  # MRT/Metro (CN: 地鐵)
    "計程車", # Taxi (CN: 出租車)
    "優格",  # Yogurt (CN: 酸奶)
    "馬鈴薯", # Potato (CN: 土豆)

    # Tech/System
    "網路",  # Internet (CN: 網絡)
    "影片",  # Video (CN: 視頻)
    "螢幕",  # Screen (CN: 屏幕)
    "設定",  # Settings (CN: 設置)
    "部落格", # Blog (CN: 博客)
    "訊息",  # Message (CN: 信息)
    "列印",  # Print (CN: 打印)
  ]

  # Mainland vocabulary appearing in Traditional characters
  # Indicates the text is likely S→T converted Mainland content
  CN_IN_TRAD_MARKERS = [
    # Daily Life
    "盒飯", "方便面", "自行車", "公交車", "地鐵", "出租車", "土豆",

    # Tech/System
    "網絡", "視頻", "屏幕", "設置", "博客", "信息", "打印",

    # Mainland Slang
    "牛逼", "傻逼", "土豪", "屌絲", "學霸", "姥姥",
  ]

  # "Lazy Conversion" artifacts - clear signs of poor S→T conversion
  # These are errors where simplified→traditional mapping was incorrect
  BAD_CONVERSION_MARKERS = [
    "以后",  # Should be 以後
    "皇後",  # Should be 皇后
    "干什么", # Should be 幹什麼
    "干活",  # Should be 幹活
    "斗争",  # Should be 鬥爭
  ]

  # Detect the variant of Traditional Chinese text
  def self.detect_variant(text : String) : Variant
    hk_score = 0
    tw_score = 0
    cn_score = 0
    artifact_score = 0

    HK_MARKERS.each { |word| hk_score += text.scan(word).size }
    TW_MARKERS.each { |word| tw_score += text.scan(word).size }
    CN_IN_TRAD_MARKERS.each { |word| cn_score += text.scan(word).size }

    # Artifacts count double - they're definitive indicators
    BAD_CONVERSION_MARKERS.each { |word| artifact_score += text.scan(word).size * 2 }

    cn_total = cn_score + artifact_score
    total = hk_score + tw_score + cn_total

    return Variant::Unknown if total == 0

    if hk_score > tw_score && hk_score > cn_total
      Variant::HongKong
    elsif tw_score > hk_score && tw_score > cn_total
      Variant::Taiwan
    elsif cn_total > tw_score && cn_total > hk_score
      Variant::MainlandInTrad
    else
      Variant::Unknown
    end
  end

  # Get the recommended conversion profile for a variant
  def self.get_profile(variant : Variant) : Symbol
    case variant
    when Variant::HongKong       then :hk2s
    when Variant::Taiwan         then :tw2sp
    when Variant::MainlandInTrad then :t2s
    else                              :t2s
    end
  end

  # Detect variant and return recommended profile
  def self.detect_profile(text : String) : Symbol
    get_profile(detect_variant(text))
  end
end
