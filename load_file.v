module vhammll2

import os
import strconv
import regex

const older_type_keywords = ['d', 'discrete', 'c', 'continuous', 'string', 'basket']
const older_flag_keywords = ['i', 'ignore', 'c', 'class', 'm', 'meta']
const newer_flag_chars = 'cimwCDTS'


// load_file returns a struct containing the datafile's contents,
// suitable for generating a classifier
//
// Example:
// ```sh
// ds := load_file('datasets/iris.tab')
// ```
pub fn load_file(path string, opts LoadOptions) Dataset {
	mut ds := Dataset{}
	ds = match file_type(path) {
		'orange_newer' { load_orange_newer_file(path, opts) }
		'orange_older' { load_orange_older_file(path, opts) }
		'arff' { load_arff_file(path) }
		'UKDA' { load_orange_newer_file(path, opts) }
		'csv' { load_csv_file(path) }
		else { panic('unrecognized file type for "${path}": expected arff, csv, an older-format Orange file, or a newer-format Orange file with exactly one c# class attribute') }
	}

	ds.LoadOptions = opts
	ds.pre_balance_prevalences_class_counts = ds.class_counts.clone()
	return ds
}

// file_type returns a string identifying how a dataset is structured or
// formatted, eg 'orange_newer', 'orange_older', 'arff', or 'csv'.
// On the assumption that an 'orange_older' file will always identify
// a class attribute by having 'c' or 'class' in the third header line,
// all other tab-delimited datafiles will be typed as 'orange_newer'.
//
// Example:
// ```v
// assert file_type('datasets/iris.tab') == 'orange_older'
// ```
// pub fn file_type(path string) string {
// 	header := os.read_lines(path.trim_space()) or { panic('Failed to open ${path} in file_type()') }
// 	// header := os.read_lines(path.trim_space())!
// 	if os.file_ext(path) == '.arff' {
// 		return 'arff'
// 	}
// 	if os.file_ext(path) == '.csv' {
// 		return 'csv'
// 	}
// 	if header[2].split('\t').any(it == 'c' || it == 'class') {
// 		return 'orange_older'
// 	}
// 	return 'orange_newer'
// }

// file_type returns 'arff', 'csv', 'orange_older', 'orange_newer' or 'unknown'.
// A tab-delimited file is 'orange_newer' only if exactly one header field
// carries a class flag (a prefix containing 'c' before the '#', eg 'c#gender'
// or 'cD#gender'). Files that are neither orange_older nor orange_newer by
// this rule, including newer-style files with no class attribute or with
// more than one, are typed 'unknown'.
pub fn file_type(path string) string {
	ext := os.file_ext(path)
	if ext == '.arff' {
		return 'arff'
	}
	if ext == '.csv' {
		return 'csv'
	}
	lines := os.read_lines(path.trim_space()) or { return 'unknown' }
	return orange_file_type(lines)
}

// orange_file_type classifies the lines of a tab-delimited file.
// orange_newer requires exactly one class-flagged header field.
fn orange_file_type(lines []string) string {
	if lines.len == 0 || lines[0].trim_space() == '' {
		return 'unknown'
	}
	classes := newer_class_count(lines[0])
	if classes == 1 {
		return 'orange_newer'
	}
	if classes == 0 && is_orange_older(lines) {
		return 'orange_older'
	}
	return 'unknown'
}

// newer_class_count returns how many header fields carry a 'c' (class) flag,
// ie a valid flag prefix containing 'c' before the '#'.
fn newer_class_count(header string) int {
	mut n := 0
	for field in header.trim_right('\r').split('\t') {
		f := field.trim_space()
		if !has_newer_flag_prefix(f) {
			continue
		}
		idx := f.index('#') or { continue }
		if f[..idx].contains('c') {
			n++
		}
	}
	return n
}

// has_newer_flag_prefix is true for names like 'c#class' or 'CD#age'.
fn has_newer_flag_prefix(field string) bool {
	idx := field.index('#') or { return false }
	if idx == 0 {
		return false
	}
	for ch in field[..idx] {
		if !newer_flag_chars.contains(ch.ascii_str()) {
			return false
		}
	}
	return true
}

fn is_orange_older(lines []string) bool {
	if lines.len < 3 {
		return false
	}
	names := lines[0].trim_right('\r').split('\t')
	types := lines[1].trim_right('\r').split('\t')
	flags := lines[2].trim_right('\r').split('\t')
	if types.len != names.len || flags.len > names.len {
		return false
	}
	mut has_type_evidence := false
	for t in types {
		tt := t.trim_space()
		if tt == '' {
			return false
		}
		if tt in older_type_keywords || tt.contains(' ') {
			has_type_evidence = true
		}
	}
	if !has_type_evidence {
		return false
	}
	for f in flags {
		if !valid_older_flag_field(f) {
			return false
		}
	}
	return true
}

// valid_older_flag_field accepts an empty field or space-separated tokens
// from older_flag_keywords, where '-dc' is followed by its value token.
fn valid_older_flag_field(field string) bool {
	tokens := field.trim_space().split(' ').filter(it != '')
	mut i := 0
	for i < tokens.len {
		if tokens[i] == '-dc' {
			i += 2
			continue
		}
		if tokens[i] !in older_flag_keywords {
			return false
		}
		i += 1
	}
	return true
}

fn extract_words(line string) []string {
	mut splitted := []string{}
	for tab_splitted in line.split('\t') {
		splitted << tab_splitted
	}
	// println('splitted: $splitted')
	return splitted
}

// infer_type_from_data
fn infer_type_from_data(values []string, lo LoadOptions) string {
	no_missing_values := values.filter(it !in lo.missings)
	// if no data, 'i'
	if no_missing_values.len == 0 {
		return 'i'
	}
	// if all the elements are identical, then the attribute is useless, so 'i'
	if uniques(no_missing_values).len == 1 {
		return 'i'
	}
	// else, examine individual data elements
	mut re := regex.regex_opt(r'[g-zG-Z]+') or { panic(err) }
	// if any nonmissing element has nonnumeric values
	for element in no_missing_values {
		start, _ := re.find(element)
		if start >= 0 { // ie contains nonnumeric
			return 'D'
		}
	}
	// at this point, we assume all the values are numeric
	// test that non-missing integer values are all in the range for discrete attributes
	// verify that there are no non-integer values
	if no_missing_values.any(it.contains('.')) {
		return 'C'
	}
	if no_missing_values.map(it.int()).all(it in lo.integer_range_for_discrete) {
		return 'D'
	}
	return 'C'
}

fn replace_missing_value(w string, missings []string) f32 {
	if w in missings {
		return nan[f32]()
	}
	return f32(strconv.atof_quick(w))
}

// get_useful_continuous_attributes returns a map from attribute index
// to its float32 value array for every continuous attribute in ds
// that has more than one distinct value (i.e. is usable for training).
// Missing values are replaced with a sentinel before storage.
fn get_useful_continuous_attributes(ds Dataset) map[int][]f32 {
	// initialize the values of the result to -max_f32, to indicate missing values
	// mut min_value := f32(0.)
	// mut max_value := f32{0.}
	mut cont_att := map[int][]f32{}
	for i in 0 .. ds.attribute_names.len {
		if ds.attribute_types[i] == 'C' && element_counts(ds.data[i]).len != 1 {
			nums := ds.data[i].map(replace_missing_value(it, ds.missings))
			cont_att[i] = nums
		}
	}
	return cont_att
}

// get_useful_discrete_attributes returns a map from attribute index
// to its string value array for every discrete attribute in ds that
// has more than one distinct value (i.e. is usable for training).
fn get_useful_discrete_attributes(ds Dataset) map[int][]string {
	mut disc_att := map[int][]string{}
	for i in 0 .. ds.attribute_names.len {
		// println('i: $i ds.attribute_types[i]: ${ds.attribute_types[i]} uniques(ds.data[i]).len: ${uniques(ds.data[i]).len}')
		if ds.attribute_types[i] == 'D' && uniques(ds.data[i]).len != 1 {
			disc_att[i] = ds.data[i]
		}
	}
	// println('disc_att: $disc_att')
	return disc_att
}

// set_class_struct identifies the class attribute in ds (the one
// typed 'c', or the last discrete attribute if none is explicitly
// marked) and returns a populated Class struct with the class name,
// index, unique class values, and per-class instance counts.
fn set_class_struct(ds Dataset) Class {
	mut cl := Class{}
	// find the attribute whose type is 'c'
	mut i := identify_class_attribute(ds.attribute_types)
	// println('i in set_class_struct: $i')
	// i == -1 if no class attribute found
	// in this case, set the last Discrete attribute as the class
	// attribute if it does not have a coded type
	if i == -1 {
		i = ds.attribute_names.len
		discrete_atts := ds.useful_discrete_attributes.keys()
		// println('discrete_atts: $discrete_atts')
		for {
			// println('i: ${i}')
			if i in discrete_atts || i < 0 {
				break
			} else {
				i -= 1
			}
		}
	}
	if i < 0 {
		return Class{}
	} else {
		cl = Class{
			class_name:                ds.attribute_names[i]
			class_index:               i
			class_values:              ds.data[i]
			class_counts:              element_counts(ds.data[i])
			prepurge_class_values_len: ds.data[i].len
			// class_counts: class_counts
			classes:                   uniques(ds.data[i])
		}
	}

	return cl
}

// identify_class_attribute returns the index for the class attribute; if
// none found, returns -1
fn identify_class_attribute(attribute_types []string) int {
	for i, val in attribute_types {
		if val == 'c' {
			return i
		}
	}
	return -1
}
