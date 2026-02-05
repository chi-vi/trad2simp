# Trie-based dictionary for efficient maximum forward matching
class Trad2Simp::Dictionary
  # Trie node
  private class Node
    property value : String?
    property children : Hash(Char, Node)

    def initialize
      @value = nil
      @children = Hash(Char, Node).new
    end
  end

  @root : Node
  getter max_key_length : Int32 = 0

  def initialize
    @root = Node.new
  end

  # Add a key-value pair to the dictionary
  # If the key already exists, the value is overwritten
  def add(key : String, value : String)
    node = @root
    key.each_char do |char|
      node = node.children[char] ||= Node.new
    end
    node.value = value
    @max_key_length = {key.size, @max_key_length}.max
  end

  # Look up the longest matching key starting at position `start` in `text`
  # Returns {replacement, match_length} or nil if no match
  def lookup(text : String, start : Int32) : Tuple(String, Int32)?
    node = @root
    last_match : Tuple(String, Int32)? = nil
    pos = start
    length = 0

    text[start..].each_char do |char|
      child = node.children[char]?
      break unless child

      node = child
      length += 1

      if node.value
        last_match = {node.value.not_nil!, length}
      end
    end

    last_match
  end

  # Load dictionary from a TSV file content
  # Format: key\tvalue (multiple values separated by spaces, we take the first)
  def self.load(content : String) : Dictionary
    dict = Dictionary.new

    content.each_line do |line|
      # Skip comments and empty lines
      next if line.starts_with?('#') || line.strip.empty?

      parts = line.split('\t', 2)
      next if parts.size < 2

      key = parts[0]
      # Take the first value if multiple are provided (space-separated)
      value = parts[1].split(' ').first

      dict.add(key, value)
    end

    dict
  end

  # Merge another dictionary into this one
  # The other dictionary's values take precedence
  def merge!(other : Dictionary)
    merge_node(@root, other.@root)
  end

  private def merge_node(target : Node, source : Node)
    target.value = source.value if source.value

    source.children.each do |char, source_child|
      if target_child = target.children[char]?
        merge_node(target_child, source_child)
      else
        target.children[char] = source_child
      end
    end
  end
end
