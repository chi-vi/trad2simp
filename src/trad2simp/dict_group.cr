# Dictionary Group that returns the first match from a list of dictionaries
# This implements OpenCC's DictGroup semantics where the first dictionary
# in the list takes priority for any given key.
class Trad2Simp::DictGroup
  @dicts : Array(Dictionary)
  @max_key_length : Int32

  def initialize(@dicts : Array(Dictionary))
    @max_key_length = @dicts.map(&.max_key_length).max? || 0
  end

  def initialize(dict : Dictionary)
    @dicts = [dict]
    @max_key_length = dict.max_key_length
  end

  # Look up the longest matching key starting at position `start` in `text`
  # Returns the first match found from any dictionary in the group
  # Dictionaries are checked in order, first match wins for each length
  def lookup(text : String, start : Int32) : Tuple(String, Int32)?
    best_match : Tuple(String, Int32)? = nil

    # For each dictionary, find its best match
    @dicts.each do |dict|
      if match = dict.lookup(text, start)
        replacement, length = match
        # Keep the longest match overall
        if best_match.nil? || length > best_match.not_nil![1]
          best_match = match
        elsif length == best_match.not_nil![1]
          # Same length - first dictionary wins, so keep existing
        end
      end
    end

    best_match
  end
end
