# Traditional Chinese to Simplified Chinese conversion library
# Reimplements OpenCC functionality for Taiwan/Hong Kong variants
#
# Uses the same multi-step conversion chain algorithm as OpenCC:
# - Each conversion mode is a chain of steps executed sequentially
# - Each step uses a DictGroup where first match from dictionary list wins
module Trad2Simp
  VERSION = "0.1.0"

  # Data files embedded at compile time
  TS_CHARACTERS   = {{ read_file("#{__DIR__}/data/TSCharacters.txt") }}
  TS_PHRASES      = {{ read_file("#{__DIR__}/data/TSPhrases.txt") }}
  TW_VARIANTS     = {{ read_file("#{__DIR__}/data/TWVariantsRevPhrases.txt") }}
  TW_VARIANTS_REV = {{ read_file("#{__DIR__}/data/TWVariantsRev.txt") }}
  HK_VARIANTS     = {{ read_file("#{__DIR__}/data/HKVariantsRevPhrases.txt") }}
  TW_PHRASES_REV  = {{ read_file("#{__DIR__}/data/TWPhrasesRev.txt") }}

  # Lazy-loaded conversion chains
  @@t2s_chain : ConversionChain?
  @@tw2s_chain : ConversionChain?
  @@tw2sp_chain : ConversionChain?
  @@hk2s_chain : ConversionChain?

  # Generic Traditional → Simplified conversion
  # Chain: TSPhrases + TSCharacters
  def self.t2s(text : String) : String
    chain = @@t2s_chain ||= begin
      # Single step: T→S with phrases taking priority over characters
      step1 = Converter.new(DictGroup.new([
        Dictionary.load(TS_PHRASES),
        Dictionary.load(TS_CHARACTERS),
      ]))
      ConversionChain.new([step1])
    end
    chain.convert(text)
  end

  # Taiwan Traditional → Simplified conversion
  # Chain: [TWVariantsRevPhrases + TWVariantsRev] → [TSPhrases + TSCharacters]
  #
  # Step 1: Convert Taiwan variants to OpenCC Standard Traditional
  #         TWVariantsRevPhrases has phrase exceptions (著作 stays as 著作)
  #         TWVariantsRev has character mappings (著→着, 群→羣, etc.)
  #
  # Step 2: Convert OpenCC Standard Traditional to Simplified
  #         TSPhrases handles phrase conversions
  #         TSCharacters handles character conversions (羣→群 undoes the intermediate step)
  def self.tw2s(text : String) : String
    chain = @@tw2s_chain ||= begin
      # Step 1: Taiwan → OpenCC Standard Traditional
      step1 = Converter.new(DictGroup.new([
        Dictionary.load(TW_VARIANTS),
        Dictionary.load(TW_VARIANTS_REV),
      ]))
      # Step 2: OpenCC Standard Traditional → Simplified
      step2 = Converter.new(DictGroup.new([
        Dictionary.load(TS_PHRASES),
        Dictionary.load(TS_CHARACTERS),
      ]))
      ConversionChain.new([step1, step2])
    end
    chain.convert(text)
  end

  # Taiwan Traditional → Simplified with Mainland Chinese idioms
  # Chain: [TWPhrasesRev + TWVariantsRevPhrases + TWVariantsRev] → [TSPhrases + TSCharacters]
  #
  # Step 1: Convert Taiwan phrases + variants to OpenCC Standard Traditional
  #         TWPhrasesRev converts Taiwan idioms (滑鼠→鼠標, 軟體→軟件)
  #         TWVariantsRevPhrases has phrase exceptions
  #         TWVariantsRev has character mappings
  #
  # Step 2: Convert OpenCC Standard Traditional to Simplified
  def self.tw2sp(text : String) : String
    chain = @@tw2sp_chain ||= begin
      # Step 1: Taiwan phrases + variants → OpenCC Standard Traditional
      step1 = Converter.new(DictGroup.new([
        Dictionary.load(TW_PHRASES_REV),
        Dictionary.load(TW_VARIANTS),
        Dictionary.load(TW_VARIANTS_REV),
      ]))
      # Step 2: OpenCC Standard Traditional → Simplified
      step2 = Converter.new(DictGroup.new([
        Dictionary.load(TS_PHRASES),
        Dictionary.load(TS_CHARACTERS),
      ]))
      ConversionChain.new([step1, step2])
    end
    chain.convert(text)
  end

  # Hong Kong Traditional → Simplified conversion
  # Chain: [HKVariantsRevPhrases] → [TSPhrases + TSCharacters]
  def self.hk2s(text : String) : String
    chain = @@hk2s_chain ||= begin
      # Step 1: Hong Kong variants normalization
      step1 = Converter.new(DictGroup.new([
        Dictionary.load(HK_VARIANTS),
      ]))
      # Step 2: OpenCC Standard Traditional → Simplified
      step2 = Converter.new(DictGroup.new([
        Dictionary.load(TS_PHRASES),
        Dictionary.load(TS_CHARACTERS),
      ]))
      ConversionChain.new([step1, step2])
    end
    chain.convert(text)
  end

  # Detect the variant of Traditional Chinese text
  # Returns Detector::Variant enum (Taiwan, HongKong, MainlandInTrad, Unknown)
  def self.detect_variant(text : String) : Detector::Variant
    Detector.detect_variant(text)
  end

  # Detect and return the recommended conversion profile
  # Returns :tw2sp, :hk2s, or :t2s
  def self.detect_profile(text : String) : Symbol
    Detector.detect_profile(text)
  end

  # Auto-detect variant and convert using the appropriate profile
  # Analyzes a sample of text to determine the best converter, then applies it
  def self.convert(text : String, sample : String? = nil) : String
    profile = detect_profile(sample || text)
    case profile
    when :tw2sp then tw2sp(text)
    when :hk2s  then hk2s(text)
    else             t2s(text)
    end
  end
end

require "./trad2simp/dictionary"
require "./trad2simp/dict_group"
require "./trad2simp/converter"
require "./trad2simp/detector"
