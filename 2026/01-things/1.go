// https://adventofcode.com/2026/day/1

package main

import (
	"aoc/utils-go"
	"aoc/utils-go/coordinate"
	"aoc/utils-go/matrix"
	"fmt"
	"strconv"
	"time"

	"github.com/rameshputalapattu/heapq"
)

const aocDay int = 1

type coord = coordinate.Coord
type mat = matrix.Matrix[string]

//  ____            _     _
// |  _ \ __ _ _ __| |_  / |
// | |_) / _` | '__| __| | |
// |  __/ (_| | |  | |_  | |
// |_|   \__,_|_|   \__| |_|

func less(a, b [2]int) bool {
	return a[1] > b[1]
}

func First(lines []string) (strigifiedResult string) {
	pq := heapq.NewPQWithItems([][2]int{}, less)

	often := make(map[int]int)

	for _, line := range lines {
		// fmt.Println(line)
		nr, _ := strconv.Atoi(line)
		often[nr]++
	}

	for k, v := range often {
		pq.Push([2]int{k, v})
	}

	x1 := pq.Pop()
	x2 := pq.Pop()
	x3 := pq.Pop()

	strigifiedResult = fmt.Sprint(x1[0] * x2[0] * x3[0])
	return strigifiedResult
}

// Your puzzle answer was 30132480

//  ____            _     ____
// |  _ \ __ _ _ __| |_  |___ \
// | |_) / _` | '__| __|   __) |
// |  __/ (_| | |  | |_   / __/
// |_|   \__,_|_|   \__| |_____|

func less2(a, b [2]int) bool {
	return a[1] < b[1]
}

func Second(lines []string) (strigifiedResult string) {
	pq := heapq.NewPQWithItems([][2]int{}, less2)

	often := make(map[int]int)

	for _, line := range lines {
		nr, _ := strconv.Atoi(line)
		often[nr]++
	}

	for k, v := range often {
		pq.Push([2]int{k, v})
	}

	x1 := pq.Pop()
	x2 := pq.Pop()
	x3 := pq.Pop()

	strigifiedResult = fmt.Sprint(x1[0] * x2[0] * x3[0])
	return strigifiedResult
}

// Your puzzle answer was 13971330.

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
