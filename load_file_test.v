module vhammll2

import os

fn testsuite_begin() {
	if os.is_dir('tempfolders/tempfolder_load_file') {
		os.rmdir_all('tempfolders/tempfolder_load_file') or { panic(err) }
	}
	os.mkdir_all('tempfolders/tempfolder_load_file')!
}

fn testsuite_end() {
	os.rmdir_all('tempfolders/tempfolder_load_file') or { panic(err) }
}

fn test_file_name() {
  assert os.exists('datasets/testdata/developer.tab')
  assert os.exists('datasets/bcw350train.txt')
  assert file_type('datasets/bcw350train.txt') == 'orange_older'
}
fn test_file_type() {
	assert file_type('datasets/testdata/developer.tab') == 'orange_newer'
	assert file_type('datasets/iris.tab') == 'orange_older'
	assert file_type('datasets/ESL.arff') == 'arff'
	home_dir := os.home_dir()
	// if os.exists(home_dir + '/UKDA') {
	// 	assert file_type(home_dir + '/UKDA/UKDA-8156-tab/tab/mcs6_cm_accelerometer_derived.tab') == 'UKDA'
	// } else {
	// 	println('UKDA files not found; skipping tests on UKDA datasets')
	// }
}

fn test_older_with_class_flag() {
	lines := ['a\tb\tc', 'discrete\tcontinuous\td', '\t\tclass']
	assert orange_file_type(lines) == 'orange_older'
}

fn test_older_without_class_flag() {
	lines := ['a\tb', 'd\tc', '', '1\t2.5']
	assert orange_file_type(lines) == 'orange_older'
}

fn test_older_with_value_list_and_dont_care() {
	lines := ['color\tsize', 'red green blue\tcontinuous', '-dc ?\tmeta', 'red\t3']
	assert orange_file_type(lines) == 'orange_older'
}

fn test_newer_with_prefixes() {
	lines := ['c#class\tC#age\tm#id', 'a\t3\tx1', 'b\t4\tx2']
	assert orange_file_type(lines) == 'orange_newer'
}

// a newer-style file with no class-flagged attribute is no longer orange_newer
fn test_newer_without_prefixes() {
	lines := ['name\tage\tspecies', 'bob\t30\tcat', 'amy\t25\tdog']
	assert orange_file_type(lines) == 'unknown'
}

fn test_short_file_does_not_panic() {
	assert orange_file_type(['a\tb', '1\t2']) == 'unknown'
}

fn test_empty_or_blank_is_unknown() {
	assert orange_file_type([]string{}) == 'unknown'
	assert orange_file_type(['   ', 'x']) == 'unknown'
}

fn test_invalid_flag_line_is_not_older() {
	lines := ['a\tb', 'd\tc', 'bogus\tclass']
	assert orange_file_type(lines) == 'unknown'
}

fn test_newer_requires_exactly_one_class() {
	assert orange_file_type(['c#y\tC#x', 'a\t1']) == 'orange_newer'
	assert orange_file_type(['cD#y\tC#x', 'a\t1']) == 'orange_newer'
	assert orange_file_type(['c#y\tc#z\tC#x', 'a\tb\t1']) == 'unknown'
	assert orange_file_type(['C#x\tD#y', '1\ta']) == 'unknown'
}

fn test_class_flag_must_be_a_real_prefix() {
	assert orange_file_type(['abc#y\tx', 'a\t1']) == 'unknown'
	assert orange_file_type(['#c\tx', 'a\t1']) == 'unknown'
	assert orange_file_type(['class\tx', 'a\t1']) == 'unknown'
}

fn test_newer_tolerates_whitespace_and_crlf() {
	assert orange_file_type(['  c#y \tC#x\r', 'a\t1\r']) == 'orange_newer'
}

fn test_newer_with_weights_and_meta_columns() {
	assert orange_file_type(['m#id\tw#wt\tc#y\tC#x', 'r1\t1\ta\t3']) == 'orange_newer'
}

fn test_older_unaffected_by_newer_rule() {
	assert orange_file_type(['a\tb\tc', 'discrete\tcontinuous\td', '\t\tclass']) == 'orange_older'
}

fn test_extensions_and_missing_file() ! {
	dir := os.join_path(os.temp_dir(), 'vhammll2_ft_${os.getpid()}')
	os.mkdir_all(dir)!
	defer { os.rmdir_all(dir) or {} }
	assert file_type(os.join_path(dir, 'x.csv')) == 'csv'
	assert file_type(os.join_path(dir, 'x.arff')) == 'arff'
	assert file_type(os.join_path(dir, 'missing.tab')) == 'unknown'
	empty := os.join_path(dir, 'empty.tab')
	os.write_file(empty, '')!
	assert file_type(empty) == 'unknown'
}

/*
The existing attribute type codes are, for orange-newer:
Attribute names in the column header can be preceded with a label followed by a hash. Use c for class and m for meta attribute, i to ignore a column, w for weights column, and C, D, T, S for continuous, discrete, time, and string attribute types. Examples: C#mph, mS#name, i#dummy.
If no prefix, treat numbers as continuous, otherwise discrete
*/
fn test_infer_type_from_data() {
	lo := LoadOptions{}
	assert infer_type_from_data([], lo) == 'i' // ignore if no data

	assert infer_type_from_data(['1', '2', '3'], lo) == 'D' // all integers,

	assert infer_type_from_data(['3', '3', '3'], lo) == 'i'
	assert infer_type_from_data(['', '', '', '?'], lo) == 'i'
	assert infer_type_from_data(['', '?', '1', '2', '3'], lo) == 'D'
	assert infer_type_from_data(['', '?', '1', '2', '3', '10'], lo) == 'D'
	assert infer_type_from_data(['', '?', '1', '2', '3', '10', '-8', '-1'], lo) == 'C'
	assert infer_type_from_data(['', '?', '1', '2', '3', '22'], lo) == 'C'
	assert infer_type_from_data(['i', '', 'w', 'cD', 'C', 'm', '', 'T', 'S', ''], lo) == 'D'
	assert infer_type_from_data(['3.14', '2'], lo) == 'C'
	assert infer_type_from_data(['?', '', '3.14', '2'], lo) == 'C'
	assert infer_type_from_data(['?', '', '4800', '3.14', '2'], lo) == 'C'
}

fn test_load_file() {
	mut ds := Dataset{}
	ds = load_file('datasets/testdata/developer.tab')
	assert ds.Class == Class{
		class_name:                           'gender'
		class_index:                          3
		classes:                              ['m', 'f', 'X']
		class_values:                         ['m', 'm', 'm', 'f', 'f', 'm', 'X', 'f', 'm', 'm',
			'm', 'X', 'm']
		missing_class_values:                 []
		class_counts:                         {
			'm': 8
			'f': 3
			'X': 2
		}
		pre_balance_prevalences_class_counts: {
			'm': 8
			'f': 3
			'X': 2
		}
		lcm_class_counts:                     0
		prepurge_class_values_len:            13
		postpurge_class_counts:               {}
		postpurge_lcm_class_counts:           0
	}

	assert ds.attribute_names == ['firstname', 'lastname', 'age', 'gender', 'height', 'weight',
		'SEC', 'city', 'number', 'negative']
	assert ds.attribute_types == ['i', 'D', 'C', 'c', 'C', 'C', 'D', 'D', 'C', 'C']
	// println(ds.useful_continuous_attributes)
	assert is_nan(ds.useful_continuous_attributes[4][5])
	assert is_nan(ds.useful_continuous_attributes[9][9])
	assert ds.useful_discrete_attributes[6] == ['4', '5', '3', '?', '2', '4', '2', '4', '2', '4',
		'4', '3', '3']
}

fn test_load_file_with_purging() ! {
	// first, no purging
	mut ds := Dataset{}
	mut datafile := 'datasets/testdata/class_missing_developer.tab'
	ds = load_file(datafile)
	assert ds.Class == Class{
		class_name:                           'gender'
		class_index:                          3
		classes:                              ['m', '', 'f', 'X', '?']
		class_values:                         ['m', 'm', 'm', '', 'f', 'f', 'm', 'X', '?', 'f',
			'm', 'm', 'm', 'X', 'm']
		missing_class_values:                 []
		class_counts:                         {
			'm': 8
			'':  1
			'f': 3
			'X': 2
			'?': 1
		}
		pre_balance_prevalences_class_counts: {
			'm': 8
			'':  1
			'f': 3
			'X': 2
			'?': 1
		}
		lcm_class_counts:                     0
		prepurge_class_values_len:            15
		postpurge_class_counts:               {}
		postpurge_lcm_class_counts:           0
	}

	// repeat with purging of instances where the class value is missing
	ds = load_file(datafile, class_missing_purge_flag: true)
	assert ds.Class == Class{
		class_name:                           'gender'
		class_index:                          3
		classes:                              ['m', 'f', 'X']
		class_values:                         ['m', 'm', 'm', 'f', 'f', 'm', 'X', 'f', 'm', 'm',
			'm', 'X', 'm']
		missing_class_values:                 []
		class_counts:                         {
			'm': 8
			'f': 3
			'X': 2
		}
		pre_balance_prevalences_class_counts: {
			'm': 8
			'f': 3
			'X': 2
		}
		lcm_class_counts:                     0
		prepurge_class_values_len:            15
		postpurge_class_counts:               {}
		postpurge_lcm_class_counts:           0
	}
}
