module vhammll2

// import arrays
import math.unsigned

fn test_combinations() {
	assert combinations([1, -2, 3, 6, 0], min: 2) == [[1, -2], [1, 3], [1, 6], [1, 0], [-2, 3],
		[-2, 6], [-2, 0], [3, 6], [3, 0], [6, 0], [1, -2, 3], [1, -2, 6], [1, -2, 0], [1, 3, 6],
		[1, 3, 0], [1, 6, 0], [-2, 3, 6], [-2, 3, 0], [-2, 6, 0], [3, 6, 0], [1, -2, 3, 6],
		[1, -2, 3, 0], [1, -2, 6, 0], [1, 3, 6, 0], [-2, 3, 6, 0], [1, -2, 3, 6, 0]]
	assert combinations([1.0, 2, 3, 4, 5, 6], min: 2) == [[1.0, 2.0], [1.0, 3.0], [1.0, 4.0],
		[1.0, 5.0], [1.0, 6.0], [2.0, 3.0], [2.0, 4.0], [2.0, 5.0], [2.0, 6.0], [3.0, 4.0], [3.0,
			5.0], [3.0, 6.0], [4.0, 5.0], [4.0, 6.0], [5.0, 6.0], [1.0, 2.0, 3.0], [1.0, 2.0, 4.0],
		[1.0, 2.0, 5.0], [1.0, 2.0, 6.0], [1.0, 3.0, 4.0], [1.0, 3.0, 5.0], [1.0, 3.0, 6.0],
		[1.0, 4.0, 5.0], [1.0, 4.0, 6.0], [1.0, 5.0, 6.0], [2.0, 3.0, 4.0], [2.0, 3.0, 5.0],
		[2.0, 3.0, 6.0], [2.0, 4.0, 5.0], [2.0, 4.0, 6.0], [2.0, 5.0, 6.0], [3.0, 4.0, 5.0],
		[3.0, 4.0, 6.0], [3.0, 5.0, 6.0], [4.0, 5.0, 6.0], [1.0, 2.0, 3.0, 4.0], [1.0, 2.0, 3.0,
			5.0], [1.0, 2.0, 3.0, 6.0], [1.0, 2.0, 4.0, 5.0], [1.0, 2.0, 4.0, 6.0],
		[1.0, 2.0, 5.0, 6.0], [1.0, 3.0, 4.0, 5.0], [1.0, 3.0, 4.0, 6.0], [1.0, 3.0, 5.0, 6.0],
		[1.0, 4.0, 5.0, 6.0], [2.0, 3.0, 4.0, 5.0], [2.0, 3.0, 4.0, 6.0], [2.0, 3.0, 5.0, 6.0],
		[2.0, 4.0, 5.0, 6.0], [3.0, 4.0, 5.0, 6.0], [1.0, 2.0, 3.0, 4.0, 5.0],
		[1.0, 2.0, 3.0, 4.0, 6.0], [1.0, 2.0, 3.0, 5.0, 6.0], [1.0, 2.0, 4.0, 5.0, 6.0],
		[1.0, 3.0, 4.0, 5.0, 6.0], [2.0, 3.0, 4.0, 5.0, 6.0], [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]]
	assert combinations([u8(1), 2], min: 2) == [[u8(1), 2]]
	assert combinations(['a', 'b'], min: 2) == [['a', 'b']]
	assert combinations('Henry'.split(''), min: 2) == [['H', 'e'], ['H', 'n'], ['H', 'r'], ['H',
		'y'], ['e', 'n'], ['e', 'r'], ['e', 'y'], ['n', 'r'], ['n', 'y'], ['r', 'y'], ['H', 'e',
		'n'], ['H', 'e', 'r'], ['H', 'e', 'y'], ['H', 'n', 'r'], ['H', 'n', 'y'], ['H', 'r', 'y'],
		['e', 'n', 'r'], ['e', 'n', 'y'], ['e', 'r', 'y'], ['n', 'r', 'y'], ['H', 'e', 'n', 'r'],
		['H', 'e', 'n', 'y'], ['H', 'e', 'r', 'y'], ['H', 'n', 'r', 'y'], ['e', 'n', 'r', 'y'],
		['H', 'e', 'n', 'r', 'y']]
	assert combinations('quick brown fox'.split(''), min: 12, max: 12).len == 455
	assert combinations([1, -2, 3, 6, 0], min: 3, max: 3) == [
		[1, -2, 3],
		[1, -2, 6],
		[1, -2, 0],
		[1, 3, 6],
		[1, 3, 0],
		[1, 6, 0],
		[-2, 3, 6],
		[-2, 3, 0],
		[-2, 6, 0],
		[3, 6, 0],
	]
	assert combinations([1, -2, 3, 6, 0], min: 3, max: 4) == [
		[1, -2, 3],
		[1, -2, 6],
		[1, -2, 0],
		[1, 3, 6],
		[1, 3, 0],
		[1, 6, 0],
		[-2, 3, 6],
		[-2, 3, 0],
		[-2, 6, 0],
		[3, 6, 0],
		[1, -2, 3, 6],
		[1, -2, 3, 0],
		[1, -2, 6, 0],
		[1, 3, 6, 0],
		[-2, 3, 6, 0],
	]

	assert combinations([1, -2, 3, 6, 0], min: 5, max: 5) == [
		[1, -2, 3, 6, 0],
	]
	assert combinations([1, -2, 3, 6, 0], min: 4, max: 4) == [
		[1, -2, 3, 6],
		[1, -2, 3, 0],
		[1, -2, 6, 0],
		[1, 3, 6, 0],
		[-2, 3, 6, 0],
	]
	assert combinations([1, -2, 3, 6, 0], min: 4, max: 5) == [
		[1, -2, 3, 6],
		[1, -2, 3, 0],
		[1, -2, 6, 0],
		[1, 3, 6, 0],
		[-2, 3, 6, 0],
		[1, -2, 3, 6, 0],
	]
}

fn test_idx_true() {}

fn test_transpose() {
	matrix := [['1', '2', '3'], ['4', '5', '6']]
	assert transpose(matrix) == [['1', '4'], ['2', '5'], ['3', '6']]
	matrix2 := [[1, 2, 3], [4, 5, 6]]
	assert transpose(matrix2) == [[1, 4], [2, 5], [3, 6]]
}

fn test_element_counts() {
	a := []int{}
	assert element_counts(a) == {}
	b := []string{}
	assert element_counts(b) == {}
	c := [2.1, 4.4, 0, 1]
	assert element_counts(c) == {
		2.1: 1
		4.4: 1
		0.0: 1
		1.0: 1
	}
	assert element_counts(['i']) == {
		'i': 1
	}
	mut elements := ['i', '', 'w', 'cD', 'C', 'm', '', 'T', 'S', '']
	assert element_counts(elements) == {
		'i':  1
		'':   3
		'w':  1
		'cD': 1
		'C':  1
		'm':  1
		'T':  1
		'S':  1
	}
}

fn test_parse_range() {
	assert parse_range('256,257') == [256, 257]
	assert parse_range('') == [0]
	assert parse_range('256,257,abc') == [256, 257, 0]
	assert parse_range('abc,3') == [0, 3]
	assert parse_range('3,3') == [3, 3]
	assert parse_range('4,5,2') == [4, 5, 2]
	assert parse_range('0') == [0]
	assert parse_range('5') == [5]
	assert parse_range('0,0,1,2,2') == [0, 0, 1, 2, 2]
}

fn test_parse_paths() {
	assert parse_paths('').len == 0
	assert parse_paths('abc123') == ['abc123']
	assert parse_paths('abc,123,0,bd12') == ['abc', '123', '0', 'bd12']
}

fn test_discretize_attribute_with_range_check() {
	assert discretize_attribute_with_range_check([]int{}, 0, 5, 1) == []
	assert discretize_attribute_with_range_check([nan[f64]()], 0.0, 5.0, 1) == [0]
	assert discretize_attribute_with_range_check([0.0], 1.0, 5.0, 1) == [0]
	assert discretize_attribute_with_range_check([10.0], 1.0, 5.0, 1) == [0]
	mut values := [1, 6, 9, 10, 0, -1, 12]
	assert discretize_attribute_with_range_check(values, 0, 10, 2) == [1, 2, 2, 2, 1, 0, 0]
	assert discretize_attribute_with_range_check(values, -5, 15, 4) == [2, 3, 3, 4, 2, 1, 4]
}

fn test_bin_values_array() {}

fn test_bin_single_value() {}

// test_convert_to_one_bit
// fn test_convert_to_one_bit() {
// 	assert convert_to_one_bit(0) == 0
// 	assert convert_to_one_bit(1) == 1
// 	assert convert_to_one_bit(3) == 8
// 	assert convert_to_one_bit(8) == 256
// 	assert convert_to_one_bit(16) == 65536
// 	assert convert_to_one_bit(31) == 2147483648
// 	assert convert_to_one_bit(32) == 1 // wraps around
// }

// test_hamming_distance
fn test_hamming_distance() {
	assert hamming_distance([u32(1)], [u32(0)]) == 1
	assert hamming_distance([u32(1)], [u32(2)]) == 2
	assert hamming_distance([u32(1)], [u32(1)]) == 0
	assert hamming_distance([u32(0)], [u32(0)]) == 0
	assert hamming_distance([u32(1), u32(1), u32(1), u32(0)], [u32(0), u32(2), u32(1), u32(0)]) == 3
}

fn test_gcd() {}

fn test_gcd_u128() {}

// test_lcm
fn test_lcm() {
	mut arr := [2, 3, 8]
	assert lcm(arr) == 24
	arr = [11, 22, 33, 44, 55, 66]
	assert lcm(arr) == 660
	arr = [5421, 5923, 6742, 5949, 5958]
	assert lcm(arr) == 142089045253252578
	arr = [5421, 5923, 6742, 5949, 5958, 6131, 5918]
	assert lcm(arr) == 0
	arr = [4684, 4132, 4072, 4401, 4351, 3795, 4063, 4188, 4177, 4137]
	assert lcm(arr) == 0
}

fn test_lcm_u128() {
	mut arr := [2, 3, 8]
	assert lcm_u128(arr) == unsigned.Uint128{24, 0}
	arr = [11, 22, 33, 44, 55, 66]
	assert lcm_u128(arr) == unsigned.Uint128{660, 0}
	arr = [5421, 5923, 6742, 5949, 5958]
	assert lcm_u128(arr) == unsigned.Uint128{142089045253252578, 0}
	arr = [5421, 5923, 6742, 5949, 5958, 6131, 5918]
	assert lcm_u128(arr).str() == '2577726743948719313369562'
	// class counts for the mnist training set (60,000 cases)
	arr = [5421, 5923, 5842, 6742, 5949, 5958, 6131, 5918, 6265, 5851]
	assert lcm_u128(arr).str() == '276006689320991032513398787039572030'
}

fn test_f64_from_bits() {}

fn test_f64_bits() {}

fn test_f32_from_bits() {}

fn test_f32_bits() {}

fn test_nan() {}

fn test_is_nan() {}

fn test_array_min() {
	assert array_min([1.0, 2.0, 3.0]) == 1.0
	assert array_min([3, -8, 2, 0]) == -8
	assert array_min([0]) == 0
}

fn test_array_max() {
	assert array_max([1.0, 2.0, 3.0]) == 3.0
	assert array_max([3, -8, 2, 0]) == 3
	assert array_max([0]) == 0
}

fn test_array_sum() {
	assert array_sum([1.0, 2.0, 3.0]) == 6.0
	assert array_sum([3, -8, 2, 0]) == -3
	assert array_sum([0]) == 0
}

fn test_array_multiply() {
	assert array_multiply([]f64{}, []f64{}) == []f64{}
	assert array_multiply([1], [0]) == [0]
	assert array_multiply([3, -8, 2, 0], [1, -10, 0, 44]) == [3, 80, 0, 0]
}

fn test_uniques() {
	assert uniques([1]) == [1]
	assert uniques([1, 4, 5, 1, 1, 4]) == [1, 4, 5]
	assert uniques(['a', 'b', 'a']) == ['a', 'b']
	assert uniques([0.1, 0.11]) == [0.1, 0.11]
	assert uniques([]u8{}) == []u8{}
	assert uniques([[173, 5], [175, 0], [167, 11], [149, 11], [168, 9], [173, 5], [0, 15], [175,
		3], [170, 9], [175, 0], [174, 0], [152, 13], [167, 11], [149, 11], [168, 9], [165, 0],
		[125, 13], [151, 9], [0, 15], [160, 6], [146, 11], [144, 11], [160, 5], [170, 9], [175,
			0], [167, 10], [162, 12], [161, 12], [170, 7], [169, 7], [175, 0], [170, 9], [175,
			0], [167, 10], [162, 12], [161, 12], [167, 10], [162, 12], [161, 12], [154, 13], [160,
			5], [160, 5], [147, 11], [129, 12], [173, 5], [175, 0], [167, 11], [149, 11], [168,
			9], [173, 5], [175, 0], [170, 9], [175, 0], [162, 7], [151, 13], [52, 15], [164, 2],
		[167, 11], [149, 11], [168, 9], [174, 1], [137, 12], [164, 7], [53, 16], [162, 9], [146,
			11], [104, 15], [172, 8], [170, 9], [175, 0], [167, 10], [162, 12], [161, 12], [172,
			8], [161, 8], [175, 0], [172, 8], [170, 9], [175, 0], [167, 10], [162, 12], [161, 12],
		[167, 10], [162, 12], [161, 12], [162, 8], [154, 13], [78, 15], [162, 8], [147, 11], [25,
			13]]) == [
		[173, 5],
		[175, 0],
		[167, 11],
		[149, 11],
		[168, 9],
		[0, 15],
		[175, 3],
		[170, 9],
		[174, 0],
		[152, 13],
		[165, 0],
		[125, 13],
		[151, 9],
		[160, 6],
		[146, 11],
		[144, 11],
		[160, 5],
		[167, 10],
		[162, 12],
		[161, 12],
		[170, 7],
		[169, 7],
		[154, 13],
		[147, 11],
		[129, 12],
		[162, 7],
		[151, 13],
		[52, 15],
		[164, 2],
		[174, 1],
		[137, 12],
		[164, 7],
		[53, 16],
		[162, 9],
		[104, 15],
		[172, 8],
		[161, 8],
		[162, 8],
		[78, 15],
		[25, 13],
	]
}

fn test_find() {}

fn test_idx_max() {
	assert idx_max([5]) == 0
	assert idx_max([3.4, 3.4, 3.4]) == 0
}

fn test_idxs_max() {
	assert idxs_max([5]) == [0]
	assert idxs_max([3.4, 3.4, 3.4]) == [0, 1, 2]
	assert idxs_max([2, 4, 3]) == [1]
	assert idxs_max([2, 4, 3, 4]) == [1, 3]
}

fn test_idxs_zero() {}

fn test_idxs_match() {}

fn test_get_binning() {}

fn test_get_map_key_for_max_and_min_value() {
	mut m := {
		'a': 4
		'b': 7
		'c': 0
		'd': -12
		'e': -2
	}
	assert get_map_key_for_max_value(m) == 'b'
	assert get_map_key_for_min_value(m) == 'd'
}

// test_plurality_vote
fn test_plurality_vote() ? {
	assert plurality_vote(['a', 'a', 'b']) == 'a'
	assert plurality_vote([]) == ''
	assert plurality_vote(['a']) == 'a'
	assert plurality_vote(['a', 'a', 'b', 'b']) == ''
	assert plurality_vote(['a', 'a', 'b', 'c']) == 'a'
}

// test_majority_vote
fn test_majority_vote() ? {
	assert majority_vote(['a', 'a', 'b']) == 'a'
	assert majority_vote([]) == ''
	assert majority_vote(['a']) == 'a'
	assert majority_vote(['a', 'a', 'b', 'b']) == ''
	assert majority_vote(['a', 'a', 'b', 'c']) == ''
}

fn test_close() {
	assert close(1.0, 1.0)
	assert close(1.000000001, 1.0) == false
	assert close(f32(1.000000001), f32(1.0))
}

fn test_chlk1() {
	println(g_b('This should show in bold green'))
	println(dg('Printout in dark grey'))
	println(m_('Now for magenta!'))
	println(r_b('This should be bold red text.'))
	println(rgb('Bold red text on green background'))
}

fn test_purge_array() {
	assert purge_array([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10], []int{}) == [0, 1, 2, 3, 4, 5, 6, 7,
		8, 9, 10]
	assert purge_array([]int{}, []int{}) == []
	assert purge_array([]int{}, [3]) == []
	assert purge_array([2, 3, 4, 5, 6, 7, 8, 9, 10], [0]) == [3, 4, 5, 6, 7, 8, 9, 10]
	assert purge_array([2, 3, 4, 5, 6, 7, 8, 9, 10], [10]) == [2, 3, 4, 5, 6, 7, 8, 9, 10]
	assert purge_array([2, 3, 4, 5, 6, 7, 8, 9, 10], [1, 8]) == [2, 4, 5, 6, 7, 8, 9]
	assert purge_array(['?', '', 'NA', ' '], [1, 2]) == ['?', ' ']
}

fn test_filter_array_by_index() {
	assert filter_array_by_index([36, 40, 66], [0]) == [36]
	assert filter_array_by_index([36, 40, 66], [0, 1]) == [36, 40]
	assert filter_array_by_index([36, 40, 66], [1, 0]) == [36, 40]
	assert filter_array_by_index([36, 40, 66], [2, 0]) == [36, 66]
	assert filter_array_by_index([36, 40, 66], [1, 2]) == [40, 66]
	assert filter_array_by_index([]int{}, [0]) == []
	assert filter_array_by_index([36, 40, 66], [0, 5]) == [36]
	assert filter_array_by_index([36, 40, 66], [5, 1, 1]) == [40]
	assert filter_array_by_index([]string{}, [0]) == []
}

fn test_pick_array_elements_by_index() {
	assert pick_array_elements_by_index([36, 40, 66], [0]) == [36]
	assert pick_array_elements_by_index([36, 40, 66], [0, 1]) == [36, 40]
	assert pick_array_elements_by_index([36, 40, 66], [1, 0]) == [40, 36]
	assert pick_array_elements_by_index([36, 40, 66], [2, 0]) == [66, 36]
	assert pick_array_elements_by_index([36, 40, 66], [1, 2]) == [40, 66]
	assert pick_array_elements_by_index([36, 40, 66], []int{}) == []
	assert pick_array_elements_by_index([]int{}, [0]) == []
	assert pick_array_elements_by_index([36, 40, 66], [0, 5]) == [36]
	assert pick_array_elements_by_index([36, 40, 66], [5, 1, 1]) == [40, 40]
	assert pick_array_elements_by_index([]string{}, [0]) == []
}


fn test_keeps_only_listed_indices() {
	assert filter_array_by_index(['a', 'b', 'c', 'd', 'e'], [0, 2, 4]) == ['a', 'c', 'e']
}

fn test_empty_keep_list_returns_empty() {
	result := filter_array_by_index(['a', 'b', 'c'], []int{})
	assert result.len == 0
}

fn test_empty_array_returns_empty() {
	result := filter_array_by_index([]string{}, [0, 1, 2])
	assert result.len == 0
}

fn test_keep_all_indices_returns_copy_of_array() {
	input := ['x', 'y', 'z']
	assert filter_array_by_index(input, [0, 1, 2]) == input
}

fn test_out_of_range_indices_are_ignored() {
	assert filter_array_by_index(['a', 'b', 'c'], [1, 5, 99, -1]) == ['b']
}

fn test_duplicate_indices_do_not_duplicate_elements() {
	assert filter_array_by_index(['a', 'b', 'c'], [1, 1, 1]) == ['b']
}

fn test_result_preserves_original_order_not_keep_order() {
	assert filter_array_by_index(['a', 'b', 'c', 'd'], [3, 0, 2]) == ['a', 'c', 'd']
}

fn test_first_and_last_elements() {
	input := ['first', 'mid', 'last']
	assert filter_array_by_index(input, [0]) == ['first']
	assert filter_array_by_index(input, [input.len - 1]) == ['last']
}

fn test_does_not_modify_input() {
	input := ['a', 'b', 'c']
	keep := [0, 2]
	_ := filter_array_by_index(input, keep)
	assert input == ['a', 'b', 'c']
	assert keep == [0, 2]
}

fn test_generic_over_ints() {
	assert filter_array_by_index([10, 20, 30, 40], [1, 3]) == [20, 40]
}

fn test_generic_over_f64() {
	assert filter_array_by_index([1.5, 2.5, 3.5], [0, 2]) == [1.5, 3.5]
}

fn test_generic_over_nested_arrays() {
	input := [['a', 'b'], ['c'], ['d', 'e', 'f']]
	assert filter_array_by_index(input, [0, 2]) == [['a', 'b'], ['d', 'e', 'f']]
}

fn test_complementary_indices_partition_the_array() {
	input := ['r0', 'r1', 'r2', 'r3', 'r4', 'r5']
	left := filter_array_by_index(input, [0, 1, 2])
	right := filter_array_by_index(input, [3, 4, 5])
	assert (left.len + right.len) == input.len
	mut combined := left.clone()
	combined << right
	assert combined == input
}

fn test_basic_wrap() {
	got := wrap_words(['Ave verum corpus natum', 'de Maria Virgine'], 20)
	assert got == 'Ave verum corpus<br>natum de Maria<br>Virgine'
}

fn test_narrow_width() {
	got := wrap_words(['Ave verum corpus natum', 'de Maria Virgine'], 10)
	assert got == 'Ave verum<br>corpus<br>natum de<br>Maria<br>Virgine'
}

fn test_elements_joined_with_spaces() {
	assert wrap_words(['Ave', 'verum'], 20) == 'Ave verum'
}

fn test_exact_fit_does_not_break() {
	assert wrap_words(['abc', 'de'], 6) == 'abc de'
}

fn test_one_over_breaks() {
	assert wrap_words(['abc', 'de'], 5) == 'abc<br>de'
}

fn test_overlong_word_kept_intact() {
	assert wrap_words(['abcdefghij', 'k'], 5) == 'abcdefghij<br>k'
}

fn test_empty_array() {
	assert wrap_words([]string{}, 10) == ''
}

fn test_blank_elements_and_extra_whitespace() {
	assert wrap_words(['  a  ', '', ' b'], 10) == 'a b'
}

fn test_non_positive_width_no_wrap() {
	assert wrap_words(['a', 'b', 'c'], 0) == 'a b c'
	assert wrap_words(['a', 'b', 'c'], -3) == 'a b c'
}

fn test_unicode_counts_runes_not_bytes() {
	// 'été' is 3 runes but 5 bytes; 'été à' is 5 runes
	assert wrap_words(['été', 'à', 'Noël'], 5) == 'été à<br>Noël'
}

fn test_single_word() {
	assert wrap_words(['Gloria'], 3) == 'Gloria'
}

