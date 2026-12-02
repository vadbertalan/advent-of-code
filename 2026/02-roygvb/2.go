// https://adventofcode.com/2026/day/2

package main

import (
	"aoc/utils-go"
	"aoc/utils-go/coordinate"
	"aoc/utils-go/matrix"
	"fmt"
	"strconv"
	"strings"
	"time"
)

const aocDay int = 2

type coord = coordinate.Coord
type mat = matrix.Matrix[string]

//  ____            _     _
// |  _ \ __ _ _ __| |_  / |
// | |_) / _` | '__| __| | |
// |  __/ (_| | |  | |_  | |
// |_|   \__,_|_|   \__| |_|

var COLORS = [6]string{"r", "o", "y", "g", "b", "v"}
var COLORS_MAP = map[string]int{
	"r": 0,
	"o": 1,
	"y": 2,
	"g": 3,
	"b": 4,
	"v": 5,
}

// joinResults turns per-line results into "a,b,c" (one value per program line).
func joinResults(results []int) string {
	parts := make([]string, len(results))
	for i, r := range results {
		parts[i] = strconv.Itoa(r)
	}
	return strings.Join(parts, ",")
}

func First(lines []string) (strigifiedResult string) {
	results := make([]int, 0, len(lines))

	for _, line := range lines {
		result := 0
		i := 0
		for _, char := range line {
			s := string(char)
			next_i := COLORS_MAP[s]
			if i == next_i {
				result += 6
			} else {
				if next_i > i {
					result += next_i - i
				} else {
					result += 6 - i + next_i
				}
			}
			i = next_i
		}
		results = append(results, result)
	}

	strigifiedResult = joinResults(results)
	return strigifiedResult
}

// Your puzzle answer was 3411.

//  ____            _     ____
// |  _ \ __ _ _ __| |_  |___ \
// | |_) / _` | '__| __|   __) |
// |  __/ (_| | |  | |_   / __/
// |_|   \__,_|_|   \__| |_____|

func Second(lines []string) (strigifiedResult string) {
	results := make([]int, 0, len(lines))

	for _, line := range lines {
		result := 0
		i := 0
		freq := make(map[string]int)
		for _, char := range line {
			s := string(char)
			freq[s]++
		}

		progLen := len(line)

		for progLen > 0 {
			maxLocalDist := 0
			next_color := "r"
			for k, v := range freq {
				if v == 0 {
					continue
				}
				next_i := COLORS_MAP[k]
				if i == next_i {
					maxLocalDist = 6
					next_color = k
					break
				} else {
					if next_i > i {
						if next_i-i > maxLocalDist {
							maxLocalDist = next_i - i
							next_color = k
						}
					} else {
						if 6-i+next_i > maxLocalDist {
							maxLocalDist = 6 - i + next_i
							next_color = k
						}
					}
				}
			}
			i = COLORS_MAP[next_color]

			result += maxLocalDist
			progLen--
			freq[next_color]--

			result += freq[next_color] * 6
			progLen -= freq[next_color]
			freq[next_color] = 0
		}

		results = append(results, result)
	}

	strigifiedResult = joinResults(results)
	return strigifiedResult
}

// Your puzzle answer was 5623.

func main() {
	startTime := time.Now()

	inputFileExtension := utils.GetInputFileExt(2)

	lines := utils.ReadLines(fmt.Sprintf("%d.%s", aocDay, inputFileExtension))

	fmt.Println("--- First ---")
	result := First(lines)
	fmt.Println(result)

	fmt.Println("\n--- Second ---")
	result = Second(lines)
	fmt.Println(result)

	programDuration := time.Since(startTime).Seconds()

	fmt.Printf("\n✨ Finished in %.3f seconds\n", programDuration)
}
