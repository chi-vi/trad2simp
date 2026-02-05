# Core conversion logic using maximum forward matching
class Trad2Simp::Converter
  def initialize(@dict : DictGroup)
  end

  # Alternate constructor for single dictionary
  def initialize(dict : Dictionary)
    @dict = DictGroup.new(dict)
  end

  # Convert text using maximum forward matching
  # For each position, find the longest matching key and replace it
  # If no match, keep the original character
  def convert(text : String) : String
    result = String::Builder.new
    chars = text.chars
    i = 0

    while i < chars.size
      if match = @dict.lookup(text, i)
        replacement, length = match
        result << replacement
        i += length
      else
        result << chars[i]
        i += 1
      end
    end

    result.to_s
  end
end

# Conversion chain that applies multiple converters in sequence
# Each step's output becomes the next step's input
class Trad2Simp::ConversionChain
  def initialize(@steps : Array(Converter))
  end

  def convert(text : String) : String
    result = text
    @steps.each do |step|
      result = step.convert(result)
    end
    result
  end
end
