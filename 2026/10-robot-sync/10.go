// https://adventofcode.com/2026/day/10

package main

import (
	"aoc/utils-go"
	"aoc/utils-go/coordinate"
	"aoc/utils-go/dijkstra"
	"aoc/utils-go/matrix"
	"fmt"
	"time"
)

const aocDay int = 10

type coord = coordinate.Coord
type mat = matrix.Matrix[string]

//  ____            _     _
// |  _ \ __ _ _ __| |_  / |
// | |_) / _` | '__| __| | |
// |  __/ (_| | |  | |_  | |
// |_|   \__,_|_|   \__| |_|

func dijkstraFromStartToEndCoord(m mat, startCoord coord, endCoord coord) int {
	isEnd := func(c coord) bool { return c == endCoord }

	neighbors := func(c coord) (edges []dijkstra.Edge[coord]) {
		for _, offset := range coordinate.GetOffsetsArray(false) {
			newCoord := c.GetNewCoord(offset.Dir)

			if !m.IsValidCoord(newCoord) || m.At(newCoord) == "#" {
				continue
			}

			edges = append(edges, dijkstra.Edge[coord]{To: newCoord, Cost: 1})
		}
		return edges
	}

	return dijkstra.ShortestPath(startCoord, isEnd, neighbors)
}

func First(lines []string) (strigifiedResult string) {
	result := 1

	mi := 0
	for i, line := range lines {
		if line == "" || i == len(lines)-1 {
			results := []int{}
			lastI := i
			if i == len(lines)-1 {
				lastI = i + 1
			}
			m := matrix.ParseStringMatrix(lines[mi:lastI])

			robots := m.GetAllCoordsWhich(func(value string) bool {
				return value == "@"
			})
			ss := m.GetAllCoordsWhich(func(value string) bool {
				return value == "S"
			})

			pairs := utils.Zip(robots, ss)

			for _, pair := range pairs {
				results = append(results, dijkstraFromStartToEndCoord(m, pair.First, pair.Second))
			}

			result *= utils.Sum(results)
			mi = i + 1
		}
	}

	strigifiedResult = fmt.Sprint(result)
	return strigifiedResult
}

// Your puzzle answer was 60345040896.

//  ____            _     ____
// |  _ \ __ _ _ __| |_  |___ \
// | |_) / _` | '__| __|   __) |
// |  __/ (_| | |  | |_   / __/
// |_|   \__,_|_|   \__| |_____|

func Second(lines []string) (strigifiedResult string) {
	result := 0

	strigifiedResult = fmt.Sprint(result)
	return strigifiedResult
}

func main() {
	startTime := time.Now()

	inputFileExtension := utils.GetInputFileExt(1)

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
