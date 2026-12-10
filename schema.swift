// https://adventofcode.com/yyyy/day/dd

import Foundation
import Utils

let aocDay: Int = 999

typealias Mat = Matrix<String>

//  ____            _     _
// |  _ \ __ _ _ __| |_  / |
// | |_) / _` | '__| __| | |
// |  __/ (_| | |  | |_  | |
// |_|   \__,_|_|   \__| |_|

func first(_ lines: [String]) -> String {
	var result = 0

	for line in lines {
		print(line)

	}

	return "\(result)"
}

//  ____            _     ____
// |  _ \ __ _ _ __| |_  |___ \
// | |_) / _` | '__| __|   __) |
// |  __/ (_| | |  | |_   / __/
// |_|   \__,_|_|   \__| |_____|

func second(_ lines: [String]) -> String {
	var result = 0

	return "\(result)"
}

@main
struct Main {
	static func main() {
		let startTime = Date()

		let inputFileExtension = getInputFileExt(1)

		let lines = readLines("\(aocDay).\(inputFileExtension)")

		print("--- First ---")
		var result = withBigStack { first(lines) }
		print(result)

		print("\n--- Second ---")
		result = withBigStack { second(lines) }
		print(result)

		let programDuration = Date().timeIntervalSince(startTime)

		print(String(format: "\n✨ Finished in %.3f seconds", programDuration))
	}
}
