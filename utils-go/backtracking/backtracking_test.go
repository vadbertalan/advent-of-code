package backtracking

import (
	"reflect"
	"slices"
	"testing"
)

func TestPermutations(t *testing.T) {
	tests := []struct {
		name     string
		input    []int
		expected [][]int
	}{
		{"nil", nil, [][]int{{}}},
		{"empty", []int{}, [][]int{{}}},
		{"single", []int{1}, [][]int{{1}}},
		{"three", []int{1, 2, 3}, [][]int{
			{1, 2, 3}, {1, 3, 2}, {2, 1, 3}, {2, 3, 1}, {3, 1, 2}, {3, 2, 1},
		}},
		{"duplicates", []int{7, 7}, [][]int{{7, 7}, {7, 7}}},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := Permutations(test.input)
			// slices.Clone of an empty slice stays non-nil, so DeepEqual is safe.
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("Permutations(%v) = %v; want %v", test.input, result, test.expected)
			}
		})
	}
}

func TestCombinations(t *testing.T) {
	tests := []struct {
		name     string
		input    []string
		expected [][]string
	}{
		{"nil", nil, [][]string{{}}},
		{"empty", []string{}, [][]string{{}}},
		{"single", []string{"a"}, [][]string{{}, {"a"}}},
		{"three", []string{"a", "b", "c"}, [][]string{
			{}, {"a"}, {"a", "b"}, {"a", "b", "c"}, {"a", "c"}, {"b"}, {"b", "c"}, {"c"},
		}},
		{"duplicates", []string{"x", "x"}, [][]string{{}, {"x"}, {"x", "x"}, {"x"}}},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := Combinations(test.input, 0)
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("Combinations(%v) = %v; want %v", test.input, result, test.expected)
			}
		})
	}
}

func TestCombinationsMinSize(t *testing.T) {
	input := []int{1, 2, 3}
	tests := []struct {
		k        int
		expected [][]int
	}{
		{-1, Combinations(input, 0)},
		{1, [][]int{{1}, {1, 2}, {1, 2, 3}, {1, 3}, {2}, {2, 3}, {3}}},
		{2, [][]int{{1, 2}, {1, 2, 3}, {1, 3}, {2, 3}}},
		{3, [][]int{{1, 2, 3}}},
		{4, nil},
	}

	for _, test := range tests {
		result := Combinations(input, test.k)
		if !reflect.DeepEqual(result, test.expected) {
			t.Errorf("Combinations(%v, %d) = %v; want %v", input, test.k, result, test.expected)
		}
	}
}

func TestResultCounts(t *testing.T) {
	input := []int{1, 2, 3, 4, 5, 6}
	if got := len(Permutations(input)); got != 720 {
		t.Errorf("len(Permutations) = %d; want 720", got)
	}
	if got := len(Combinations(input, 0)); got != 64 {
		t.Errorf("len(Combinations) = %d; want 64", got)
	}
}

func TestResultsDoNotShareMemory(t *testing.T) {
	for name, generate := range map[string]func([]int) [][]int{
		"Permutations": Permutations[int],
		"Combinations": func(items []int) [][]int { return Combinations(items, 0) },
	} {
		t.Run(name, func(t *testing.T) {
			input := []int{1, 2, 3}
			result := generate(input)
			expected := generate(input)

			last := len(result) - 1
			result[last][0] = 99
			_ = append(result[1], 99)

			if !slices.Equal(input, []int{1, 2, 3}) {
				t.Errorf("input modified: %v", input)
			}
			if !reflect.DeepEqual(result[:last], expected[:last]) {
				t.Errorf("results share memory: %v", result)
			}
		})
	}
}

func TestCombinationsWithRepetition(t *testing.T) {
	tests := []struct {
		name     string
		input    []string
		n        int
		expected [][]string
	}{
		{"n zero", []string{"a", "b"}, 0, [][]string{{}}},
		{"empty items", nil, 2, nil},
		{"n below len", []string{"a", "b", "c"}, 1, [][]string{{"a"}, {"b"}, {"c"}}},
		{"n equals len", []string{"a", "b"}, 2, [][]string{{"a", "a"}, {"a", "b"}, {"b", "b"}}},
		{"n above len", []string{"a", "b"}, 3, [][]string{
			{"a", "a", "a"}, {"a", "a", "b"}, {"a", "b", "b"}, {"b", "b", "b"},
		}},
		{"single item", []string{"a"}, 4, [][]string{{"a", "a", "a", "a"}}},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := CombinationsWithRepetition(test.input, test.n)
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("CombinationsWithRepetition(%v, %d) = %v; want %v", test.input, test.n, result, test.expected)
			}
		})
	}
}

func TestCombinationsWithRepetitionNegativeN(t *testing.T) {
	defer func() {
		if recover() == nil {
			t.Error("expected panic for negative n")
		}
	}()
	CombinationsWithRepetition([]int{1}, -1)
}

func TestPermutationsWithRepetition(t *testing.T) {
	tests := []struct {
		name     string
		input    []string
		n        int
		expected [][]string
	}{
		{"n zero", []string{"+", "*"}, 0, [][]string{{}}},
		{"empty items", nil, 2, nil},
		{"n below len", []string{"a", "b", "c"}, 1, [][]string{{"a"}, {"b"}, {"c"}}},
		{"n equals len", []string{"+", "*"}, 2, [][]string{{"+", "+"}, {"+", "*"}, {"*", "+"}, {"*", "*"}}},
		{"n above len", []string{"0", "1"}, 3, [][]string{
			{"0", "0", "0"}, {"0", "0", "1"}, {"0", "1", "0"}, {"0", "1", "1"},
			{"1", "0", "0"}, {"1", "0", "1"}, {"1", "1", "0"}, {"1", "1", "1"},
		}},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := PermutationsWithRepetition(test.input, test.n)
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("PermutationsWithRepetition(%v, %d) = %v; want %v", test.input, test.n, result, test.expected)
			}
		})
	}
}

func TestPermutationsWithRepetitionNegativeN(t *testing.T) {
	defer func() {
		if recover() == nil {
			t.Error("expected panic for negative n")
		}
	}()
	PermutationsWithRepetition([]int{1}, -1)
}

func TestPermutationWithCutCondition(t *testing.T) {
	tests := []struct {
		name     string
		input    []int
		cut      func([]int) bool
		expected [][]int
	}{
		{"never cut", []int{1, 2, 3}, func([]int) bool { return false }, Permutations([]int{1, 2, 3})},
		{"always cut", []int{1, 2, 3}, func([]int) bool { return true }, nil},
		{"empty input", nil, func([]int) bool { return true }, [][]int{{}}},
		{"cut first item", []int{1, 2, 3}, func(p []int) bool { return p[0] != 2 }, [][]int{{2, 1, 3}, {2, 3, 1}}},
		{"cut full length only", []int{1, 2}, func(p []int) bool { return len(p) == 2 && p[1] == 1 }, [][]int{{1, 2}}},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := PermutationWithCutCondition(test.input, test.cut)
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("PermutationWithCutCondition(%v) = %v; want %v", test.input, result, test.expected)
			}
		})
	}
}

func TestPermutationWithCutConditionPrunesSubtree(t *testing.T) {
	var visited [][]int
	PermutationWithCutCondition([]int{1, 2, 3}, func(p []int) bool {
		visited = append(visited, slices.Clone(p))
		return p[0] != 3
	})

	expected := [][]int{{1}, {2}, {3}, {3, 1}, {3, 1, 2}, {3, 2}, {3, 2, 1}}
	if !reflect.DeepEqual(visited, expected) {
		t.Errorf("visited %v; want %v", visited, expected)
	}
}

func TestCombinationsWithCutCondition(t *testing.T) {
	input := []int{1, 2, 3}
	never := func([]int) bool { return false }
	always := func([]int) bool { return true }
	sumAbove3 := func(p []int) bool {
		sum := 0
		for _, v := range p {
			sum += v
		}
		return sum > 3
	}

	tests := []struct {
		name     string
		k        int
		cut      func([]int) bool
		expected [][]int
	}{
		{"never cut", 0, never, Combinations(input, 0)},
		{"always cut", 0, always, [][]int{{}}},
		{"always cut with k", 1, always, nil},
		{"sum limit", 0, sumAbove3, [][]int{{}, {1}, {1, 2}, {2}, {3}}},
		{"sum limit with k", 2, sumAbove3, [][]int{{1, 2}}},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := CombinationsWithCutCondition(input, test.k, test.cut)
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("CombinationsWithCutCondition(%v, %d) = %v; want %v", input, test.k, result, test.expected)
			}
		})
	}
}

func TestCombinationsWithCutConditionPrunesSubtree(t *testing.T) {
	var visited [][]int
	CombinationsWithCutCondition([]int{1, 2, 3}, 0, func(p []int) bool {
		visited = append(visited, slices.Clone(p))
		return p[0] == 1
	})

	expected := [][]int{{1}, {2}, {2, 3}, {3}}
	if !reflect.DeepEqual(visited, expected) {
		t.Errorf("visited %v; want %v", visited, expected)
	}
}

func TestAllCombinationsWithCutCondition(t *testing.T) {
	result := AllCombinationsWithCutCondition([]int{1, 2, 3}, func(p []int) bool { return p[len(p)-1] == 2 })

	expected := [][]int{{}, {1}, {1, 3}, {3}}
	if !reflect.DeepEqual(result, expected) {
		t.Errorf("AllCombinationsWithCutCondition = %v; want %v", result, expected)
	}
}

func TestBoundedCombinationsWithCutCondition(t *testing.T) {
	input := []int{1, 2, 3}
	tests := []struct {
		name             string
		minSize, maxSize int
		expected         [][]int
	}{
		{"max zero", 0, 0, [][]int{{}}},
		{"max below len", 0, 1, [][]int{{}, {1}, {3}}},
		{"min and max", 1, 2, [][]int{{1}, {1, 3}, {3}}},
		{"max above len", 2, 9, [][]int{{1, 3}}},
		{"max below min", 2, 1, nil},
		{"negative max", -2, -1, nil},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := BoundedCombinationsWithCutCondition(input, test.minSize, test.maxSize, func(p []int) bool {
				if len(p) > test.maxSize {
					t.Errorf("cut called with %v, longer than maxSize %d", p, test.maxSize)
				}
				return p[len(p)-1] == 2
			})
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("sizes %d..%d = %v; want %v", test.minSize, test.maxSize, result, test.expected)
			}
		})
	}
}

func TestBoundedCombinationsWithRepetitionAndCutCondition(t *testing.T) {
	never := func([]int) bool { return false }
	tests := []struct {
		name             string
		items            []int
		minSize, maxSize int
		cut              func([]int) bool
		expected         [][]int
	}{
		{"all sizes", []int{1, 2}, 0, 2, never, [][]int{{}, {1}, {1, 1}, {1, 2}, {2}, {2, 2}}},
		{"max above len", []int{1, 2}, 3, 3, never, [][]int{{1, 1, 1}, {1, 1, 2}, {1, 2, 2}, {2, 2, 2}}},
		{"cut by sum", []int{2, 3}, 1, 9, func(p []int) bool {
			sum := 0
			for _, v := range p {
				sum += v
			}
			return sum > 5
		}, [][]int{{2}, {2, 2}, {2, 3}, {3}}},
		{"empty items", nil, 0, 3, never, [][]int{{}}},
		{"max below min", []int{1}, 2, 1, never, nil},
		{"negative max", []int{1}, -2, -1, never, nil},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := BoundedCombinationsWithRepetitionAndCutCondition(test.items, test.minSize, test.maxSize, test.cut)
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("got %v; want %v", result, test.expected)
			}
		})
	}
}

func TestBoundedPermutationsWithRepetitionAndCutCondition(t *testing.T) {
	never := func([]int) bool { return false }
	tests := []struct {
		name             string
		items            []int
		minSize, maxSize int
		cut              func([]int) bool
		expected         [][]int
	}{
		{"all sizes", []int{1, 2}, 0, 2, never, [][]int{{}, {1}, {1, 1}, {1, 2}, {2}, {2, 1}, {2, 2}}},
		{"fixed size", []int{1, 2}, 3, 3, never, PermutationsWithRepetition([]int{1, 2}, 3)},
		{"cut by sum", []int{2, 3}, 1, 9, func(p []int) bool {
			sum := 0
			for _, v := range p {
				sum += v
			}
			return sum > 5
		}, [][]int{{2}, {2, 2}, {2, 3}, {3}, {3, 2}}},
		{"empty items", nil, 0, 3, never, [][]int{{}}},
		{"max below min", []int{1}, 2, 1, never, nil},
		{"negative max", []int{1}, -2, -1, never, nil},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			result := BoundedPermutationsWithRepetitionAndCutCondition(test.items, test.minSize, test.maxSize, test.cut)
			if !reflect.DeepEqual(result, test.expected) {
				t.Errorf("got %v; want %v", result, test.expected)
			}
		})
	}
}
