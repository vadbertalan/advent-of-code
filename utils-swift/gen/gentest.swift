import Foundation

let testTemplate = #"""
	import Testing
	import Utils

	@testable import {{Module}}

	func getInputLines() -> [String] {
		let lines = readLines(fileInSameDir("\(aocDay).in"))
		return lines
	}

	func getExampleInputLines() -> [String] {
		let lines = readLines(fileInSameDir("\(aocDay).exin"))
		return lines
	}

	@Suite(.serialized) struct {{Module}}Test {
		@Test func testFirst() {
			let expected = "{{FirstAnswer}}"

			let lines = getInputLines()
			let result = withBigStack { first(lines) }

			#expect(result == expected)
		}

		@Test func testFirstWithExampleInput() {
			let expected = "{{FirstAnswerExample}}"

			let lines = getExampleInputLines()
			let result = withBigStack { first(lines) }

			#expect(result == expected)
		}

		@Test func testSecond() {
			let expected = "{{SecondAnswer}}"

			let lines = getInputLines()
			let result = withBigStack { second(lines) }

			#expect(result == expected)
		}

		@Test func testSecondWithExampleInput() {
			let expected = "{{SecondAnswerExample}}"

			let lines = getExampleInputLines()
			let result = withBigStack { second(lines) }

			#expect(result == expected)
		}
	}

	"""#

func fail(_ message: String) -> Never {
	FileHandle.standardError.write(Data((message + "\n").utf8))
	exit(1)
}

// This utility generates a Swift test file
// for a specific Advent of Code challenge day and year, with provided answers for the
// first and second parts of the challenge, including example answers.
//
// Usage:
//
//	gentest <year> <day> <first_answer_example> <second_answer_example> <first_answer> <second_answer>
//
// Example:
//
//	gentest 2023 01 123 456 12345 67890
//
// The generated test file will be created in the directory of the day, with the filename
// format <day>_test.swift. The test file will contain the provided answers embedded in a template.

// So that it is seen before the output of the test
setvbuf(stdout, nil, _IOLBF, 0)

let args = CommandLine.arguments
if args.count != 7 {
	fail("Usage: gentest <year> <day> <first_example_answer> <second_example_answer> <first_answer> <second_answer>")
}

let year = args[1]
let day = args[2]

guard let dayInt = Int(day) else {
	fail("Invalid day: \(day)")
}

let dirs = ((try? FileManager.default.contentsOfDirectory(atPath: year)) ?? []).sorted()
guard let dayDirName = dirs.first(where: { Int($0.prefix(2)) == dayInt }) else {
	fail("Day directory not found")
}
let dayDir = "\(year)/\(dayDirName)"

let module = "Aoc\(year)Day\(dayDirName.prefix(2))"
let replacements = [
	"Module": module,
	"FirstAnswerExample": args[3],
	"SecondAnswerExample": args[4],
	"FirstAnswer": args[5],
	"SecondAnswer": args[6],
]

var test = testTemplate
for (name, value) in replacements {
	let escaped = value.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
	test = test.replacingOccurrences(of: "{{\(name)}}", with: escaped)
}

let filePath = "\(dayDir)/\(day)_test.swift"
do {
	try test.write(toFile: filePath, atomically: false, encoding: .utf8)
} catch {
	fail("Error creating file: \(error.localizedDescription)")
}

print("Test file generated successfully. Running the test...", filePath)

// Run the generated test
let process = Process()
process.executableURL = URL(fileURLWithPath: "testswift.sh")
process.arguments = [dayDir]
do {
	try process.run()
} catch {
	fail("Error running the test: \(error.localizedDescription)")
}
process.waitUntilExit()

if process.terminationStatus != 0 {
	print("Test execution failed")
	exit(1)
}
