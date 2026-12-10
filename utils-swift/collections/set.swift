// The set is Swift's own Set, with the method names of the Go one added.
//
//	var s = Set<Int>()
//	var s = Set([1, 2, 3])

extension Set {
	public func has(_ v: Element) -> Bool {
		return contains(v)
	}

	public mutating func add(_ v: Element) {
		insert(v)
	}

	// addMulti adds multiple values in the set
	public mutating func addMulti(_ list: Element...) {
		formUnion(list)
	}

	public mutating func clear() {
		removeAll()
	}

	public func size() -> Int {
		return count
	}

	public func getValues() -> [Element] {
		return Array(self)
	}

	public func intersect(_ s2: Set<Element>) -> Set<Element> {
		return intersection(s2)
	}

	// difference returns the subset from self, that doesn't exist in s2 (param)
	public func difference(_ s2: Set<Element>) -> Set<Element> {
		return subtracting(s2)
	}

	public func copy() -> Set<Element> {
		return self
	}
}
