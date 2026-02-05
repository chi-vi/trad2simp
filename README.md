# trad2simp

Traditional Chinese to Simplified Chinese conversion library for Crystal. Reimplements [OpenCC](https://github.com/BYVoid/OpenCC)'s conversion algorithm and dictionary logic.

## Features

- **Standard Traditional → Simplified** (`t2s`)
- **Taiwan Traditional → Simplified** (`tw2s`)
- **Taiwan Traditional → Simplified with Mainland Chinese Idioms** (`tw2sp`)
- **Hong Kong Traditional → Simplified** (`hk2s`)
- **Trie-based conversion** with maximum forward matching.
- **Sequential Conversion Chains** matching OpenCC's multi-pass architecture.
- **Embedded Dictionaries**: All data is embedded at compile time for zero runtime I/O.
- **100% Pass Rate** on official OpenCC test cases.

## Installation

Add this to your `shard.yml`:

```yaml
dependencies:
  trad2simp:
    github: chi-vi/trad2simp
```

## Usage

```crystal
require "trad2simp"

# Generic Traditional → Simplified
Trad2Simp.t2s("開放中文轉換")  # => "开放中文转换"

# Taiwan variant (handles Taiwan-specific character variants)
Trad2Simp.tw2s("臺灣")  # => "台湾"

# Taiwan variant with Idiom conversion (e.g., 滑鼠 → 鼠标, 軟體 → 软件)
Trad2Simp.tw2sp("用滑鼠點選正規表示式")  # => "用鼠标点击正则表达式"

# Hong Kong variant
Trad2Simp.hk2s("開放中文轉換")  # => "开放中文转换"
```

## How It Works

`trad2simp` correctly implements the OpenCC architecture:

1.  **Sequential Conversion Chain**: Each mode (like `tw2s`) consists of multiple conversion steps. For example, `tw2s` first normalizes Taiwan variants to "OpenCC Standard Traditional" before performing the final Simplified conversion.
2.  **DictGroup Semantics**: Within each step, multiple dictionaries are grouped. The engine uses a "first match in group" priority, ensuring that phrase-level exceptions take precedence over character mappings.
3.  **Maximum Forward Matching**: Each pass uses a Trie-based maximum matching algorithm to find the longest possible phrase match at each position.

## License

Apache-2.0 (matches OpenCC dictionary data license)
