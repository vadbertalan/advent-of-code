// https://adventofcode.com/2026/day/3

package main

import (
	"aoc/utils-go"
	"aoc/utils-go/collections"
	"aoc/utils-go/coordinate"
	"aoc/utils-go/matrix"
	"fmt"
	"time"
)

const aocDay int = 3

type coord = coordinate.Coord
type mat = matrix.Matrix[string]

//  ____            _     _
// |  _ \ __ _ _ __| |_  / |
// | |_) / _` | '__| __| | |
// |  __/ (_| | |  | |_  | |
// |_|   \__,_|_|   \__| |_|

func normalizeSquareCoords(c1, c2, c3, c4 coord) [4]coord {
	coords := collections.NewSet[coord]()
	coords.Add(c1)
	coords.Add(c2)
	coords.Add(c3)
	coords.Add(c4)
	topLeft := coords.GetValues()[0]
	for _, c := range coords.GetValues() {
		if c.Row < topLeft.Row || (c.Row == topLeft.Row && c.Col < topLeft.Col) {
			topLeft = c
		}
	}

	coords.Remove(topLeft)

	topRight := coords.GetValues()[0]
	for _, c := range coords.GetValues() {
		if c.Row < topRight.Row || (c.Row == topRight.Row && c.Col > topRight.Col) {
			topRight = c
		}
	}

	coords.Remove(topRight)

	bottomLeft := coords.GetValues()[0]
	for _, c := range coords.GetValues() {
		if c.Row > bottomLeft.Row || (c.Row == bottomLeft.Row && c.Col < bottomLeft.Col) {
			bottomLeft = c
		}
	}

	coords.Remove(bottomLeft)

	bottomRight := coords.GetValues()[0]

	return [4]coord{topLeft, topRight, bottomRight, bottomLeft}
}

func getSeenKey(c1, c2, c3, c4 coord) string {
	return fmt.Sprintf("%d-%d-%d-%d-%d-%d-%d-%d", c1.Row, c1.Col, c2.Row, c2.Col, c3.Row, c3.Col, c4.Row, c4.Col)
}

func First(lines []string) (strigifiedResult string) {
	result := 0

	m := matrix.ParseStringMatrix(lines)
	coords := []coord{}

	for i, line := range lines {
		for j, char := range line {
			if char == '#' {
				coord := coordinate.Coord{Row: i, Col: j}
				coords = append(coords, coord)
			}
		}
	}

	seenSet := collections.NewSet[string]()

	for i, coord := range coords {
		for j := i + 1; j < len(coords); j++ {
			otherCoord := coords[j]
			if coord.Col == otherCoord.Col {
				diffInHeight := utils.Abs(otherCoord.Row - coord.Row)
				topRightNewCoord := coordinate.Coord{Row: coord.Row, Col: coord.Col + diffInHeight}
				bottomRightNewCoord := coordinate.Coord{Row: otherCoord.Row, Col: otherCoord.Col + diffInHeight}
				if m.IsValidCoord(topRightNewCoord) && m.IsValidCoord(bottomRightNewCoord) {
					if m.At(topRightNewCoord) == "#" && m.At(bottomRightNewCoord) == "#" {
						normalizedCoords := normalizeSquareCoords(coord, topRightNewCoord, bottomRightNewCoord, otherCoord)
						seenKey := getSeenKey(normalizedCoords[0], normalizedCoords[1], normalizedCoords[2], normalizedCoords[3])
						if !seenSet.Has(seenKey) {
							seenSet.Add(seenKey)
							result++
						}
					}
				}
			}
		}
	}

	strigifiedResult = fmt.Sprint(result)
	return strigifiedResult
}

// Your puzzle answer was 377.

//  ____            _     ____
// |  _ \ __ _ _ __| |_  |___ \
// | |_) / _` | '__| __|   __) |
// |  __/ (_| | |  | |_   / __/
// |_|   \__,_|_|   \__| |_____|

func Second(lines []string) (strigifiedResult string) {
	result := 0

	m := matrix.ParseStringMatrix(lines)
	coords := []coord{}

	for i, line := range lines {
		for j, char := range line {
			if char == '#' {
				coord := coordinate.Coord{Row: i, Col: j}
				coords = append(coords, coord)
			}
		}
	}

	seenSet := collections.NewSet[string]()

	for i, coord := range coords {
		for j := i + 1; j < len(coords); j++ {
			otherCoord := coords[j]
			diffInRow := utils.Abs(otherCoord.Row - coord.Row)
			diffInCol := utils.Abs(otherCoord.Col - coord.Col)
			topRightNewCoord := coordinate.Coord{Row: coord.Row + diffInCol, Col: coord.Col + diffInRow}
			bottomRightNewCoord := coordinate.Coord{Row: otherCoord.Row + diffInCol, Col: otherCoord.Col + diffInRow}
			if m.IsValidCoord(topRightNewCoord) &&
				m.IsValidCoord(bottomRightNewCoord) &&
				topRightNewCoord != otherCoord &&
				bottomRightNewCoord != coord &&
				coord.ManhattanDist(bottomRightNewCoord) == otherCoord.ManhattanDist(topRightNewCoord) {
				if m.At(topRightNewCoord) == "#" && m.At(bottomRightNewCoord) == "#" {
					normalizedCoords := normalizeSquareCoords(coord, topRightNewCoord, bottomRightNewCoord, otherCoord)
					seenKey := getSeenKey(normalizedCoords[0], normalizedCoords[1], normalizedCoords[2], normalizedCoords[3])
					if !seenSet.Has(seenKey) {
						seenSet.Add(seenKey)
						result++
					}
				}
			}
		}
	}

	strigifiedResult = fmt.Sprint(result)
	return strigifiedResult
}

// 2462 too high

// how is this not a square? :))
// #....
// ..#..
// .#...
// ...#.

// Your puzzle answer was 1773.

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
