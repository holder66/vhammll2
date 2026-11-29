module vhammll2

import os
import arrays
import rand

// take a data file and partition it by random picking, into two or three partitions
// fn partition_file(partition_sizes []int, in_file string, out_files []string, random_flag bool) ! {
// 	mut header_lines := []string{}
// 	mut data_lines := []string{}
// 	// get file type, so we know how to home in on the data rows
// 	f_type := file_type(in_file)
// 	mut lines := os.read_lines(in_file)!
// 	header_lines, data_lines = match f_type {
// 		'orange_newer' { partition_orange_newer_file(lines) }
// 		'orange_older' { partition_orange_older_file(lines) }
// 		else { panic('file type of file "in_file" was not recognized') }
// 	}
// 	mut partition_size := data_lines.len / arrays.sum(partition_sizes)!
// 	// dump(partition_size)
// 	mut partition_lengths := []int{}
// 	for size in partition_sizes[..partition_sizes.len - 1] {
// 		partition_lengths << size * partition_size
// 	}
// 	partition_lengths << data_lines.len - arrays.sum(partition_lengths)!
// 	mut partition_indices := [][]int{}
// 	for length in partition_lengths {
// 		partition_indices << generate_pick_list(length, data_lines.len, partition_indices, random_flag)!
// 	}
// 	// dump(partition_indices)
// 	for i, indices in partition_indices {
// 		mut new_file := header_lines.clone()
// 		new_file << filter_array_by_index(data_lines, indices)
// 		// for s in new_file {dump(s)}
// 		if out_files.len == partition_indices.len {
// 			os.write_lines(out_files[i], new_file)!
// 		}
// 	}
// }

fn partition_file(partition_sizes []int, in_file string, out_files []string, random_flag bool) ! {
	if partition_sizes.len < 2 || partition_sizes.len > 3 {
		return error('partition_sizes must contain two or three values, got ${partition_sizes.len}')
	}
	if out_files.len != partition_sizes.len {
		return error('number of output files (${out_files.len}) does not match number of partitions (${partition_sizes.len})')
	}
	lines := os.read_lines(in_file)!
	f_type := file_type(in_file)
	
	header_lines, data_lines := match f_type {
		'orange_newer' { partition_orange_newer_file(lines) }
		'orange_older' { partition_orange_older_file(lines) }
		else { return error('file type of file "${in_file}" is not supported in partition_file()') }
	}



	size_total := arrays.sum(partition_sizes)!
	partition_size := data_lines.len / size_total
	if partition_size == 0 {
		return error('too few data rows (${data_lines.len}) for partition_sizes ${partition_sizes}')
	}

	mut partition_lengths := []int{}
	for size in partition_sizes[..partition_sizes.len - 1] {
		partition_lengths << size * partition_size
	}
	partition_lengths << data_lines.len - arrays.sum(partition_lengths)!

	mut partition_indices := [][]int{}
	for length in partition_lengths {
		partition_indices << generate_pick_list(length, data_lines.len, partition_indices,
			random_flag)!
	}

	for i, indices in partition_indices {
		mut new_file := header_lines.clone()
		dat := filter_array_by_index(data_lines, indices)
		new_file << dat
		os.write_lines(out_files[i], new_file)!
	}
}

fn partition_orange_newer_file(lines []string) ([]string, []string) {
	return lines[..1], lines[1..]
}

fn partition_orange_older_file(lines []string) ([]string, []string) {
	return lines[..3], lines[3..]
}

// generate a pick list of indices
fn generate_pick_list(list_size int, max_index int, already_picked [][]int, random_flag bool) ![]int {
	mut pick_list := []int{}
	if random_flag {
		mut n := 0
		for pick_list.len < list_size {
			n = rand.int_in_range(0, max_index) or { 0 }
			if n in pick_list || n in arrays.flatten(already_picked) {
				continue
			}
			pick_list << n
		}
		return pick_list
	} else {
		next := if already_picked.len == 0 { 0 } else { already_picked.last().last() + 1 }
		return []int{len: list_size, init: index + next}
	}
}
