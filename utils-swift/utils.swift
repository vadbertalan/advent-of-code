import Dispatch
import Foundation

// Read line by line into memory.
// All file contents is stored in the returned array.
public func readLines(_ path: String) -> [String] {
	guard let data = FileManager.default.contents(atPath: path) else {
		fatalError("open \(path): no such file or directory")
	}

	var lines = data.split(separator: UInt8(ascii: "\n"), omittingEmptySubsequences: false)
	// The newline that ends the file does not start a new line
	if lines.last?.isEmpty == true {
		lines.removeLast()
	}
	return lines.map { line in
		String(decoding: line.last == UInt8(ascii: "\r") ? line.dropLast() : line, as: UTF8.self)
	}
}

public func writeToFile(_ path: String, _ content: String) {
	do {
		try content.write(toFile: path, atomically: false, encoding: .utf8)
	} catch {
		fatalError("\(error)")
	}
}

public func appendLineToFile(_ path: String, _ line: String) {
	if !FileManager.default.fileExists(atPath: path) {
		writeToFile(path, "")
	}
	guard let file = FileHandle(forWritingAtPath: path) else {
		fatalError("cannot open \(path) for writing")
	}
	defer { file.closeFile() }

	file.seekToEndOfFile()
	file.write(Data((line + "\n").utf8))
}

// Returns the path of a file which is in the same directory as the source file calling this.
// Tests need it: they run from the repo root, not from the directory of the day.
public func fileInSameDir(_ name: String, _ sourceFile: String = #filePath) -> String {
	return URL(fileURLWithPath: sourceFile).deletingLastPathComponent().appendingPathComponent(name).path
}

private final class ResultBox<T>: @unchecked Sendable {
	let body: () -> T
	var result: T?

	init(_ body: @escaping () -> T) {
		self.body = body
	}
}

// Runs body with a 1 GB stack, which is the limit Go has too. Swift has only 8 MB on the main
// thread and 0.5 MB in tests, so a deep recursion (DFS, flood fill) would crash without this.
public func withBigStack<T>(_ body: @escaping () -> T) -> T {
	let box = ResultBox(body)
	let done = DispatchSemaphore(value: 0)
	let thread = Thread {
		box.result = box.body()
		done.signal()
	}
	thread.stackSize = 1 << 30
	thread.start()
	done.wait()
	return box.result!
}

// Converts input param strings array to an array of ints by parsing ints
public func convertToInts(_ strs: [String]) -> [Int] {
	return strs.map(atoi)
}

// Splits the string in 2 and returns the resulting 2 strings
public func splitIn2(_ str: String, _ sep: String) -> (String, String) {
	let split = str.components(separatedBy: sep)
	return (split[0], split[1])
}

// Returns the input file extension based on the command line args.
public func getInputFileExt(_ inputFileCount: Int) -> String {
	// Print each line right away even if the output is piped, so that nothing is lost on a crash
	setvbuf(stdout, nil, _IOLBF, 0)

	var flags: [(name: String, usage: String)] = []
	for i in stride(from: 2, through: inputFileCount, by: 1) {
		flags.append(
			("e\(i)", "Specify if you want to run the solution against example input number \(i), which should be put in file `XX.exin\(i)`. By default the simpler example provided in the AoC problem description is used."))
	}
	flags.append(
		("r", "Specify if you want to run the solution against the real personalized input, which should be put in file `XX.in` beforehand. By default the example provided in the AoC problem description is used."))

	func printUsage() {
		var usage = "Usage of \(CommandLine.arguments[0]):\n"
		for flag in flags {
			usage += "  -\(flag.name)\n    \t\(flag.usage)\n"
		}
		FileHandle.standardError.write(Data(usage.utf8))
	}

	var provided: Set<String> = []
	for arg in CommandLine.arguments.dropFirst() {
		guard arg.hasPrefix("-"), arg != "-", arg != "--" else {
			break
		}
		let name = String(arg.dropFirst(arg.hasPrefix("--") ? 2 : 1))
		if name == "h" || name == "help" {
			printUsage()
			exit(0)
		}
		guard flags.contains(where: { $0.name == name }) else {
			FileHandle.standardError.write(Data("flag provided but not defined: -\(name)\n".utf8))
			printUsage()
			exit(2)
		}
		provided.insert(name)
	}

	if provided.contains("r") {
		return "in"
	}

	if let useEx = stride(from: inputFileCount, to: 1, by: -1).first(where: { provided.contains("e\($0)") }) {
		print("Using example \(useEx) input")
		print("-------------------")
		return "exin\(useEx)"
	}

	print("Using example input")
	print("-------------------")
	return "exin"
}

public func solveMasodfoku(_ a: Double, _ b: Double, _ c: Double) -> (x1: Double, x2: Double) {
	if a == 0 {
		fatalError("a cannot be 0")
	}

	let delta = b * b - 4 * a * c

	if delta < 0 {
		fatalError("Equation has complex solutions")
	}

	let x1 = (-b + delta.squareRoot()) / (2 * a)
	let x2 = (-b - delta.squareRoot()) / (2 * a)

	return (x1, x2)
}

public func keys<K, V>(_ m: [K: V]) -> [K] {
	return Array(m.keys)
}

public func values<K, V>(_ m: [K: V]) -> [V] {
	return Array(m.values)
}

public func allTrue(_ arr: [Bool]) -> Bool {
	return arr.allSatisfy { $0 }
}

public func equalArr<T: Equatable>(_ a: [T], _ b: [T]) -> Bool {
	return a == b
}

public func filter<T>(_ ss: [T], _ isRemaining: (T) -> Bool) -> [T] {
	return ss.filter(isRemaining)
}

public func map<T, U>(_ ss: [T], _ transform: (T) -> U) -> [U] {
	return ss.map(transform)
}

public func every<T>(_ ss: [T], _ isValid: (T) -> Bool) -> Bool {
	return ss.allSatisfy(isValid)
}

public func some<T>(_ ss: [T], _ isValid: (T) -> Bool) -> Bool {
	return ss.contains(where: isValid)
}

// Greatest Common Divisor (GCD) - Euclidean algorithm
public func gcd(_ a: Int, _ b: Int) -> Int {
	var (a, b) = (a, b)
	while b != 0 {
		(a, b) = (b, a % b)
	}
	return a
}

// Least Common Multiple (LCM) via GCD
public func lcm(_ a: Int, _ b: Int) -> Int {
	return a / gcd(a, b) * b
}

// Least Common Multiple (LCM) via GCD for an array
public func lcmArr(_ ints: [Int]) -> Int {
	return ints.reduce(1, lcm)
}

public func parseInts(_ str: String, _ sep: String) -> [Int] {
	return str.components(separatedBy: sep).map { Int($0) ?? 0 }
}

public func contains<T: Equatable>(_ arr: [T], _ x: T) -> Bool {
	return arr.contains(x)
}

public func find<T>(_ arr: [T], _ predicate: (T) -> Bool) -> (item: T?, index: Int) {
	guard let index = arr.firstIndex(where: predicate) else {
		return (nil, -1)
	}
	return (arr[index], index)
}

public func removeOnIndexOrderPreserved<T>(_ arr: [T], _ index: Int) -> [T] {
	var ret = arr
	ret.remove(at: index)
	return ret
}

public func removeOnIndex<T>(_ arr: [T], _ index: Int) -> [T] {
	var ret = arr
	ret.swapAt(index, ret.count - 1)
	ret.removeLast()
	return ret
}

public func removeItemFromArray<T: Equatable>(_ arr: [T], _ item: T) -> [T] {
	guard let index = arr.firstIndex(of: item) else {
		return arr
	}
	return removeOnIndex(arr, index)
}

public func removeItemFromArrayAll<T: Equatable>(_ arr: [T], _ item: T) -> [T] {
	return arr.filter { $0 != item }
}

public func sum(_ arr: [Int]) -> Int {
	return arr.reduce(0, +)
}

public func getIndices(_ str: String, _ of: String) -> [Int] {
	return str.enumerated().filter { String($0.element) == of }.map { $0.offset }
}

public func shallowCopyMap<K, V>(_ m: [K: V]) -> [K: V] {
	return m
}

public func cloneArray<T>(_ arr: [T]) -> [T] {
	return arr
}

public func cloneMatrix<T>(_ matrix: [[T]]) -> [[T]] {
	return matrix
}

public func factorial(_ n: Int) -> Int {
	if n == 0 {
		return 1
	}
	return n * factorial(n - 1)
}

public func filterDuplicates<T: Hashable>(_ arr: [T]) -> [T] {
	var seen: Set<T> = []
	return arr.filter { seen.insert($0).inserted }
}

public func groupBy<T, K: Hashable>(_ arr: [T], _ keySelector: (T) -> K) -> [K: [T]] {
	return Dictionary(grouping: arr, by: keySelector)
}

public func atoi(_ s: String) -> Int {
	guard let i = Int(s) else {
		fatalError("atoi: parsing \"\(s)\": invalid syntax")
	}
	return i
}

public func strToArray(_ s: String) -> [String] {
	return s.map { String($0) }
}

public func getDigits(_ n: Int) -> [Int] {
	if n == 0 {
		return [0]
	}

	var ret: [Int] = []
	var n = n

	while n != 0 {
		ret.append(n % 10)
		n /= 10
	}

	ret.reverse()
	return ret
}

// Prints a hash map, one "key: value" entry per line, ordered by key.
public func printMap<K, V>(_ m: [K: V]) {
	print(mapToString(m), terminator: "")
}

// Returns the same text printMap prints.
public func mapToString<K, V>(_ m: [K: V]) -> String {
	return m.keys.sorted(by: isKeyBefore).map { "\($0): \(m[$0]!)\n" }.joined()
}

// Orders ints, floats and strings naturally; anything else by its printed form.
private func isKeyBefore<K>(_ a: K, _ b: K) -> Bool {
	if let x = a as? Int, let y = b as? Int {
		return x < y
	}
	if let x = a as? Double, let y = b as? Double {
		return x < y
	}
	if let x = a as? String, let y = b as? String {
		return x < y
	}
	return "\(a)" < "\(b)"
}
