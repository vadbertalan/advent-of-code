// Indexing and slicing strings with ints, which Swift does not have out of the box.
// Same rules as in Go: positions are bytes, and s[a..<b] is what s[a:b] is there.
// Unlike Go, indexing gives back a one letter string, as if it was string(s[i]).

extension String {
	public subscript(_ i: Int) -> String {
		return self[i..<(i + 1)]
	}

	public subscript(_ range: Range<Int>) -> String {
		let bytes = self.utf8
		if range.lowerBound < 0 || range.upperBound > bytes.count {
			fatalError("string index out of range [\(range.lowerBound)..<\(range.upperBound)] with length \(bytes.count)")
		}
		let start = bytes.index(bytes.startIndex, offsetBy: range.lowerBound)
		let end = bytes.index(start, offsetBy: range.count)
		return String(decoding: bytes[start..<end], as: UTF8.self)
	}

	public subscript(_ range: ClosedRange<Int>) -> String {
		return self[range.lowerBound..<(range.upperBound + 1)]
	}

	public subscript(_ range: PartialRangeFrom<Int>) -> String {
		return self[range.lowerBound..<max(range.lowerBound, self.utf8.count)]
	}

	public subscript(_ range: PartialRangeUpTo<Int>) -> String {
		return self[0..<range.upperBound]
	}

	public subscript(_ range: PartialRangeThrough<Int>) -> String {
		return self[0...range.upperBound]
	}
}
