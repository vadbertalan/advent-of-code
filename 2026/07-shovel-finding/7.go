// https://adventofcode.com/2026/day/7

package main

import (
	"aoc/utils-go"
	"aoc/utils-go/coordinate"
	"aoc/utils-go/graph"
	"aoc/utils-go/z3"
	"fmt"
	"regexp"
	"strconv"
	"strings"
	"time"
)

const aocDay int = 7

type coord = coordinate.Coord

//  ____            _     _
// |  _ \ __ _ _ __| |_  / |
// | |_) / _` | '__| __| | |
// |  __/ (_| | |  | |_  | |
// |_|   \__,_|_|   \__| |_|

const shovelKey = "SHOVEL"

func First(lines []string) (strigifiedResult string) {
	g := graph.NewWDGraph[coord, *coord]()

	for _, line := range lines {
		if strings.Contains(line, "at") {
			r := regexp.MustCompile(`(.*) is at (.*),(.*)`)
			parts := r.FindStringSubmatch(line)
			row, _ := strconv.Atoi(parts[2])
			col, _ := strconv.Atoi(parts[3])
			g.AddNodeUpsert(parts[1], coord{Row: row, Col: col})
		} else if strings.Contains(line, "between") {
			r := regexp.MustCompile(`(.*) is between (.*) and (.*)`)
			parts := r.FindStringSubmatch(line)
			g.AddEdgeUpsert(parts[1], parts[2], nil)
			g.AddEdgeUpsert(parts[1], parts[3], nil)
		} else if strings.Contains(line, "from") {
			r := regexp.MustCompile(`(.*) is (.*),(.*) from (.*)`)
			parts := r.FindStringSubmatch(line)
			row, _ := strconv.Atoi(parts[2])
			col, _ := strconv.Atoi(parts[3])
			g.AddEdgeUpsert(parts[1], parts[4], &coord{Row: row, Col: col})
		} else {
			panic("unknown input line format")
		}
	}

	var dfs func(node string) coord
	dfs = func(node string) coord {
		c, ok := g.Value(node)
		if ok {
			return c
		}

		neighbors := g.GetNeighbors(node)

		if len(neighbors) == 2 {
			n1, n2 := neighbors[0], neighbors[1]

			coord1, ok1 := g.Value(n1)
			coord2, ok2 := g.Value(n2)
			if !ok1 {
				coord1 = dfs(n1)
			}
			if !ok2 {
				coord2 = dfs(n2)
			}
			return coord{Row: (coord1.Row + coord2.Row) / 2, Col: (coord1.Col + coord2.Col) / 2}
		}

		if len(neighbors) > 2 {
			panic("shouldn't have this many neighbors")
		}

		depCoord := dfs(neighbors[0])
		ownWeight, hasWeight := g.Weight(node, neighbors[0])
		if !hasWeight {
			panic("we should have weight on this edge")
		}
		return coord{Row: depCoord.Row + ownWeight.Row, Col: depCoord.Col + ownWeight.Col}
	}

	resultCoord := dfs(shovelKey)

	strigifiedResult = fmt.Sprintf("%d,%d", resultCoord.Row, resultCoord.Col)
	return strigifiedResult
}

// Your puzzle answer was 10495,13511.

//  ____            _     ____
// |  _ \ __ _ _ __| |_  |___ \
// | |_) / _` | '__| __|   __) |
// |  __/ (_| | |  | |_   / __/
// |_|   \__,_|_|   \__| |_____|

func Second(lines []string) (strigifiedResult string) {
	rowZ3, colZ3 := z3.NewSolver(), z3.NewSolver()

	for _, line := range lines {
		if strings.Contains(line, "at") {
			r := regexp.MustCompile(`(.*) is at (.*),(.*)`)
			parts := r.FindStringSubmatch(line)
			row, _ := strconv.Atoi(parts[2])
			col, _ := strconv.Atoi(parts[3])
			rowX := rowZ3.Real(parts[1])
			colX := colZ3.Real(parts[1])
			rowZ3.Assert(rowX.Eq(z3.Lit(row)))
			colZ3.Assert(colX.Eq(z3.Lit(col)))
		} else if strings.Contains(line, "between") {
			r := regexp.MustCompile(`(.*) is between (.*) and (.*)`)
			parts := r.FindStringSubmatch(line)
			rowX := rowZ3.Real(parts[1])
			colX := colZ3.Real(parts[1])
			rowZ3.Assert(rowX.Mul(z3.Lit(2)).Eq(rowZ3.Real(parts[2]).Add(rowZ3.Real(parts[3]))))
			colZ3.Assert(colX.Mul(z3.Lit(2)).Eq(colZ3.Real(parts[2]).Add(colZ3.Real(parts[3]))))
		} else if strings.Contains(line, "from") {
			r := regexp.MustCompile(`(.*) is (.*),(.*) from (.*)`)
			parts := r.FindStringSubmatch(line)
			rowOffset, _ := strconv.Atoi(parts[2])
			colOffset, _ := strconv.Atoi(parts[3])
			rowX := rowZ3.Real(parts[1])
			colX := colZ3.Real(parts[1])
			rowZ3.Assert(rowX.Eq(rowZ3.Real(parts[4]).Add(z3.Lit(rowOffset))))
			colZ3.Assert(colX.Eq(colZ3.Real(parts[4]).Add(z3.Lit(colOffset))))
		} else {
			panic("unknown input line format")
		}
	}

	mRow, okRow := rowZ3.SolveReal()
	mCol, okCol := colZ3.SolveReal()

	if !okRow || !okCol {
		panic("something not ok")
	}
	strigifiedResult = fmt.Sprintf("%v,%v", mRow[rowZ3.Real("X")], mCol[colZ3.Real("X")])
	return strigifiedResult
}

// not ok 14257,14236
// Your puzzle answer was 14259,14236.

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
