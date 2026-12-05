// https://adventofcode.com/2026/day/5

package main

import (
	"aoc/utils-go"
	"aoc/utils-go/backtracking"
	"aoc/utils-go/collections"
	"fmt"
	"strconv"
	"strings"
	"time"
)

const aocDay int = 5

//  ____            _     _
// |  _ \ __ _ _ __| |_  / |
// | |_) / _` | '__| __| | |
// |  __/ (_| | |  | |_  | |
// |_|   \__,_|_|   \__| |_|

func eval(displayValue int, button string) int {
	if button == "[bksp]" {
		return displayValue / 10
	}
	if button == "[oct]" {
		octalStr := fmt.Sprintf("%o", displayValue)
		octalInt, _ := strconv.Atoi(octalStr)
		return octalInt
	}
	if strings.Contains(button, "->") {
		split := strings.Split(button[1:len(button)-1], "->")
		aStr, bStr := split[0], split[1]
		a, _ := strconv.Atoi(aStr)
		b, _ := strconv.Atoi(bStr)
		digits := utils.GetDigits(displayValue)
		for i, digit := range digits {
			if digit == a {
				digits[i] = b
			}
		}
		ret := 0
		for _, digit := range digits {
			ret *= 10
			ret += digit
		}
		return ret
	}
	if strings.Contains(button, "/") {
		a, _ := strconv.Atoi(strings.Split(button[:len(button)-1], "/")[1])
		return displayValue / a
	}
	if strings.Contains(button, "*") {
		a, _ := strconv.Atoi(strings.Split(button[:len(button)-1], "*")[1])
		return displayValue * a
	}

	a, _ := strconv.Atoi(button[1 : len(button)-1])
	return displayValue*10 + a
}

func evalButtonCombination(buttonCombination []string) (displayValue int) {
	for _, button := range buttonCombination {
		displayValue = eval(displayValue, button)
	}
	return displayValue
}

func First(lines []string) (strigifiedResult string) {
	buttons := strings.Split(lines[0], " ")

	buttonCombinations := backtracking.BoundedPermutationsWithRepetitionAndCutCondition(buttons, 0, 3, func(partial []string) bool {
		return false
	})

	set := collections.NewSet[int]()
	for _, buttonCombination := range buttonCombinations {
		set.Add(evalButtonCombination(buttonCombination))
	}

	strigifiedResult = fmt.Sprint(utils.Sum(set.GetValues()))
	return strigifiedResult
}

// Your puzzle answer was 20946.

//  ____            _     ____
// |  _ \ __ _ _ __| |_  |___ \
// | |_) / _` | '__| __|   __) |
// |  __/ (_| | |  | |_   / __/
// |_|   \__,_|_|   \__| |_____|

const MAX_NR = 10000

var validCache = [MAX_NR]bool{}

type ButtonType int

const (
	DIVIDER ButtonType = iota
	MULTIPLIER
	SPAWNER
	TRANSFORMER
	ZERO_TRANSFORMER
	OCTOPUS
	BACKSPACE
)

type Button struct {
	typ ButtonType
	fn  func(displayValue int) (newDisplayValue int)
}

var parsedButtons []Button

func propagateValidness(validNr int) {
	if validCache[validNr] {
		return
	}

	validCache[validNr] = true

	for _, button := range parsedButtons {
		if next := button.fn(validNr); next < MAX_NR {
			propagateValidness(next)
		}
	}
}

func parseButton(buttonStr string) Button {
	if buttonStr == "[bksp]" {
		return Button{
			typ: BACKSPACE,
			fn: func(displayValue int) (newDisplayValue int) {
				return displayValue / 10
			},
		}
	}
	if buttonStr == "[oct]" {
		return Button{
			typ: OCTOPUS,
			fn: func(displayValue int) (newDisplayValue int) {
				octalStr := fmt.Sprintf("%o", displayValue)
				octalInt, _ := strconv.Atoi(octalStr)
				return octalInt
			},
		}
	}
	if strings.Contains(buttonStr, "->") {
		split := strings.Split(buttonStr[1:len(buttonStr)-1], "->")
		aStr, bStr := split[0], split[1]
		a, _ := strconv.Atoi(aStr)
		b, _ := strconv.Atoi(bStr)
		fn := func(displayValue int) (newDisplayValue int) {
			digits := utils.GetDigits(displayValue)
			for i, digit := range digits {
				if digit == a {
					digits[i] = b
				}
			}
			ret := 0
			for _, digit := range digits {
				ret *= 10
				ret += digit
			}
			return ret
		}
		if a == 0 {
			return Button{
				typ: ZERO_TRANSFORMER,
				fn:  fn,
			}
		}
		return Button{
			typ: TRANSFORMER,
			fn:  fn,
		}
	}
	if strings.Contains(buttonStr, "/") {
		return Button{
			typ: DIVIDER,
			fn: func(displayValue int) (newDisplayValue int) {
				param, _ := strconv.Atoi(strings.Split(buttonStr[:len(buttonStr)-1], "/")[1])
				return displayValue / param
			},
		}
	}
	if strings.Contains(buttonStr, "*") {
		return Button{
			typ: MULTIPLIER,
			fn: func(displayValue int) (newDisplayValue int) {
				param, _ := strconv.Atoi(strings.Split(buttonStr[:len(buttonStr)-1], "*")[1])
				return displayValue * param
			},
		}
	}

	return Button{
		typ: SPAWNER,
		fn: func(displayValue int) (newDisplayValue int) {
			a, _ := strconv.Atoi(buttonStr[1 : len(buttonStr)-1])
			return displayValue*10 + a
		},
	}
}

func Second(lines []string) (strigifiedResult string) {
	buttons := strings.Split(lines[0], " ")
	parsedButtons = utils.Map(buttons, parseButton)
	validCache = [MAX_NR]bool{}

	propagateValidness(0)

	result := 0
	for nr := 0; nr < MAX_NR; nr++ {
		if validCache[nr] == true {
			result += nr
		}
	}

	strigifiedResult = fmt.Sprint(result)
	return strigifiedResult
}

// 269973 too low
// Your puzzle answer was 38466243.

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
