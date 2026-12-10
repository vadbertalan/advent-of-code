// swift-tools-version: 6.0

import Foundation
import PackageDescription

// The Swift files of every directory which has any. The entries are written by
// utils-swift/gen/syncdays.sh, which solveswift.sh, runswift.sh and testswift.sh all call.
//
// Scanning the directories here instead would not work: SwiftPM reuses the cached result of this
// file until its text changes, so it would not notice new or renamed days.
let sourcesByDir: [(dir: String, files: [String])] = [
	// BEGIN GENERATED
	("utils-swift", ["backtracking/backtracking.swift", "backtracking/backtracking_test.swift", "collections/collections_test.swift", "collections/deque.swift", "collections/queue.swift", "collections/set.swift", "collections/set_test.swift", "collections/stack.swift", "coordinate/coordinate.swift", "coordinate/coordinate3.swift", "coordinate/coordinate3_test.swift", "coordinate/coordinate_test.swift", "direction/direction.swift", "formulae/formulae.swift", "formulae/formulae_test.swift", "graph/dot.swift", "graph/dot_test.swift", "graph/graph.swift", "graph/graph_test.swift", "graph/tree.swift", "heapq/heapq.swift", "heapq/heapq_test.swift", "matrix/matrix.swift", "matrix/matrix_test.swift", "strings.swift", "strings_test.swift", "utils.swift", "utils_test.swift"]),
	// END GENERATED
]

// If set (e.g. to 2026/08-slug), other days are left out, so they cannot break this one's build.
let onlyDay = Context.environment["AOC_DAY"]

func isTest(_ file: String) -> Bool {
	return file.hasSuffix("_test.swift")
}

// A directory is shared by the code and its tests (and Go files, inputs), so what does not
// belong to the target has to be excluded.
func exclusions(_ dir: String, keeping sources: [String]) -> [String] {
	let path = Context.packageDirectory + "/" + dir
	let all = (try? FileManager.default.subpathsOfDirectory(atPath: path)) ?? []
	return all.filter { file in
		var isDir: ObjCBool = false
		_ = FileManager.default.fileExists(atPath: path + "/" + file, isDirectory: &isDir)
		return !isDir.boolValue && !sources.contains(file) && !file.hasSuffix(".DS_Store")
	}
}

func targets(_ dir: String, _ files: [String]) -> [Target] {
	let isUtils = dir == "utils-swift"
	let code = files.filter { !isTest($0) }
	let tests = files.filter(isTest)

	// 2026/08-slug -> Aoc2026Day08
	let name = isUtils ? "Utils" : "Aoc\(dir.prefix(4))Day\(dir.dropFirst(5).prefix(2))"

	var ret: [Target] = []
	if isUtils {
		ret.append(
			.target(
				name: name, path: dir, exclude: exclusions(dir, keeping: code), sources: code,
				// Lets the days inline and specialize the utils
				swiftSettings: [.unsafeFlags(["-cross-module-optimization"], .when(configuration: .release))]
			))
	} else if !code.isEmpty {
		ret.append(
			.executableTarget(
				name: name, dependencies: ["Utils"], path: dir, exclude: exclusions(dir, keeping: code), sources: code,
				// Lets the tests see what is not public. Warnings are left to the editor, like in Go.
				swiftSettings: [.unsafeFlags(["-enable-testing", "-suppress-warnings"], .when(configuration: .release))]
			))
	}
	if !tests.isEmpty && !(isUtils && onlyDay != nil) {
		ret.append(
			.testTarget(
				name: name + "Tests", dependencies: isUtils ? ["Utils"] : ["Utils", .target(name: name)], path: dir,
				exclude: exclusions(dir, keeping: tests), sources: tests
			))
	}
	return ret
}

let package = Package(
	name: "aoc",
	platforms: [.macOS(.v13)],
	targets:
		sourcesByDir
		.filter { onlyDay == nil || $0.dir == onlyDay || $0.dir == "utils-swift" }
		.flatMap { targets($0.dir, $0.files) },
	// Swift 6 mode would reject global variables that are not constants
	swiftLanguageModes: [.v5]
)
