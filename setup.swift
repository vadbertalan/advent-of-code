import Foundation

#if canImport(FoundationNetworking)
	import FoundationNetworking
#endif

func fail(_ message: String) -> Never {
	FileHandle.standardError.write(Data((message + "\n").utf8))
	exit(1)
}

func writeFile(_ path: String, _ data: Data) {
	if !FileManager.default.createFile(atPath: path, contents: data, attributes: [.posixPermissions: 0o755]) {
		fail("Error while creating file \(path)")
	}
}

func createSwiftFileFromSchema(_ src: String, _ dst: String, _ currentYear: Int, _ currentDay: Int) {
	guard var dataStr = try? String(contentsOfFile: src, encoding: .utf8) else {
		fail("Error while reading \(src)")
	}

	// Substitute current day variable dynamically
	dataStr = dataStr.replacingOccurrences(of: "aocDay: Int = 999", with: "aocDay: Int = \(currentDay)")
	dataStr = dataStr.replacingOccurrences(of: "yyyy/day/dd", with: "\(currentYear)/day/\(currentDay)")

	writeFile(dst, Data(dataStr.utf8))
}

final class Response: @unchecked Sendable {
	var body: Data?
	var statusCode = 0
	var error: Error?
}

func webInput(_ year: Int, _ day: Int, _ session: String) -> Data {
	// Fetch from Advent of Code website
	let url = URL(string: "https://adventofcode.com/\(year)/day/\(day)/input")!

	var req = URLRequest(url: url, timeoutInterval: 3)
	req.httpShouldHandleCookies = false
	req.setValue("session=\(session)", forHTTPHeaderField: "Cookie")
	req.setValue(ProcessInfo.processInfo.environment["AOC_USER_AGENT"] ?? "aoc-solveswift", forHTTPHeaderField: "User-Agent")

	let response = Response()
	let done = DispatchSemaphore(value: 0)
	URLSession.shared.dataTask(with: req) { body, resp, error in
		response.body = body
		response.statusCode = (resp as? HTTPURLResponse)?.statusCode ?? 0
		response.error = error
		done.signal()
	}.resume()
	done.wait()

	if let error = response.error {
		fail("Error: \(error.localizedDescription)")
	}
	guard response.statusCode == 200, let body = response.body else {
		fail("Error received from server: (possibly could not authenticate with AOC server)")
	}
	return body
}

let now = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: Date())
let currentYear = now.year!
let currentDay = now.day!

var yearInput = currentYear
var dayInput = currentDay

var args = Array(CommandLine.arguments.dropFirst())
while !args.isEmpty {
	let flag = args.removeFirst()
	guard flag == "-y" || flag == "-d" else {
		fail("Unknown option \(flag)\nUsage: swift setup.swift [-y <YEAR>] [-d <DAY>]")
	}
	guard !args.isEmpty, let value = Int(args.removeFirst()) else {
		fail("\(flag) needs a number")
	}
	if flag == "-y" {
		yearInput = value
	} else {
		dayInput = value
	}
}

// Check if the user wants to generate files for the current day and year in December (only allowed in December)
if yearInput == currentYear && dayInput == currentDay && now.month! != 12 {
	fail("Error: Falling back to current year and day is only allowed in December.")
}

// Without this there is no point in sending the request
guard let session = ProcessInfo.processInfo.environment["AOC_SESSION"], !session.isEmpty else {
	fail("Error: AOC_SESSION environment variable is not set.")
}

print("Hello, AoC warrior! ☀️\nSetting up Swift workspace for day \(dayInput), \(yearInput). GL! 🤙\n")

// Pad the folder name in case the day is <= 9
let currentDayFolderName = dayInput < 10 ? "0\(dayInput)" : "\(dayInput)"

// Create dir for year if it does not exist yet
let newFolderForYear = "\(yearInput)"
do {
	try FileManager.default.createDirectory(atPath: newFolderForYear, withIntermediateDirectories: true)
} catch {
	fail("Error while creating folder for year: \(error.localizedDescription)")
}

// Create dir for current day. If dir for day already exists, fails.
let newFolderForDay = "\(newFolderForYear)/\(currentDayFolderName)"
do {
	try FileManager.default.createDirectory(atPath: newFolderForDay, withIntermediateDirectories: false)
} catch {
	fail("Error while creating folder for day: \(error.localizedDescription)")
}

print("Created folder for problem \(currentDayFolderName), make sure to navigate into it:\n\ncd \(newFolderForDay)\n")

// Create files

let swiftFileName = "\(newFolderForDay)/\(dayInput).swift"
let inExampleFileName = "\(newFolderForDay)/\(dayInput).exin"
let inFileName = "\(newFolderForDay)/\(dayInput).in"

// Create Swift src file
createSwiftFileFromSchema("schema.swift", swiftFileName, yearInput, dayInput)

// Create input file for quick example
writeFile(inExampleFileName, Data("\n".utf8))

// Create input file
writeFile(inFileName, webInput(yearInput, dayInput, session))

print("Created files:\n- \(swiftFileName)\n- \(inExampleFileName)\n- \(inFileName)\n")
