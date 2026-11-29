module vhammll2

import os

fn testsuite_begin() {
	if os.is_dir('tempfolders/tempfolder_partition_file') {
		os.rmdir_all('tempfolders/tempfolder_partition_file') or { panic(err) }
	}
	os.mkdir_all('tempfolders/tempfolder_partition_file') or { panic(err) }
}

// fn testsuite_end() {
// 	os.rmdir_all('tempfolders/tempfolder_partition_file') or { panic(err) }
// }

fn test_partition_file() ! {
	tmp := 'tempfolders/tempfolder_partition_file'
	dev := 'datasets/testdata/developer.tab'
	partition_file([2, 1], dev, [], true) or {
		assert err.msg().contains('number of output files')
		return
	}
	assert os.is_dir_empty(tmp)
	partition_file([2, 1], dev, [
		tmp + '/developer_bigtrain.tab',
		tmp +'/developer_bigtest.tab',
	], false)!
	assert os.exists(tmp + '/developer_bigtrain.tab')
	partition_file([2, 2, 1], 'datasets/testdata/developer.tab', [
		'tempfolders/tempfolder_partition_file/developer_train.tab',
		'tempfolders/tempfolder_partition_file/developer_test.tab',
		'tempfolders/tempfolder_partition_file/developer_validate.tab',
	], false)!
	// partition_file([3, 1], 'datasets/anneal.tab', [
	// 	'tempfolders/tempfolder_partition_file/anneal_bigtrain.tab',
	// 	'tempfolders/tempfolder_partition_file/anneal_bigtest.tab',
	// ], true)!
	// // verify that the generated files are usable
	// mut result := CrossVerifyResult{}
	// mut opts := Options{
	// 	datafile_path:        'tempfolders/tempfolder_partition_file/developer_bigtrain.tab'
	// 	testfile_path:        'tempfolders/tempfolder_partition_file/developer_bigtest.tab'
	// 	command:              'verify'
	// 	show_attributes_flag: true
	// 	expanded_flag:        true
	// }
	// result = verify(opts)
	// opts.datafile_path = 'tempfolders/tempfolder_partition_file/anneal_bigtrain.tab'
	// opts.testfile_path = 'tempfolders/tempfolder_partition_file/anneal_bigtest.tab'
	// result = verify(opts)
}


// NOTE: file_type() must recognize these fixtures. I haven't seen its source,
// so adjust `header` below if your detector expects a different layout.
const test_header = ['name\tage\tclass', 'discrete\tcontinuous\tdiscrete', '\t\tclass']

fn make_fixture(dir string, n_rows int) !string {
	path := os.join_path(dir, 'input.tab')
	mut lines := test_header.clone()
	for i in 0 .. n_rows {
		lines << 'row${i}\t${i}\t${if i % 2 == 0 { 'a' } else { 'b' }}'
	}
	os.write_lines(path, lines)!
	return path
}

fn make_test_dir(name string) !string {
	dir := os.join_path(os.temp_dir(), 'vhammll2_${name}_${os.getpid()}')
	os.mkdir_all(dir)!
	return dir
}

fn test_sequential_two_partitions() ! {
	dir := make_test_dir('seq')!
	dump(dir)
	defer { os.rmdir_all(dir) or {} }
	input := make_fixture(dir, 9)!
	outs := [os.join_path(dir, 'a.tab'), os.join_path(dir, 'b.tab')]

	partition_file([2, 1], input, outs, false)!

	a := os.read_lines(outs[0])!
	dump(a)
	b := os.read_lines(outs[1])!
	assert a[..3] == test_header
	assert b[..3] == test_header
	assert a.len - 3 == 6
	assert b.len - 3 == 3
	assert a[3] == 'row0\t0\ta'
	assert a.last() == 'row5\t5\tb'
	assert b[3] == 'row6\t6\ta'
}

fn test_last_partition_takes_remainder() ! {
	dir := make_test_dir('rem')!
	defer { os.rmdir_all(dir) or {} }
	input := make_fixture(dir, 11)!
	outs := [os.join_path(dir, 'a.tab'), os.join_path(dir, 'b.tab'),
		os.join_path(dir, 'c.tab')]

	partition_file([3, 1, 1], input, outs, false)!

	// unit = 11 / 5 = 2, so lengths are 6, 2, and 3 (the remainder)
	assert os.read_lines(outs[0])!.len - 3 == 6
	assert os.read_lines(outs[1])!.len - 3 == 2
	assert os.read_lines(outs[2])!.len - 3 == 3
}

fn test_random_partitions_are_disjoint_and_complete() ! {
	dir := make_test_dir('rand')!
	defer { os.rmdir_all(dir) or {} }
	input := make_fixture(dir, 30)!
	outs := [os.join_path(dir, 'a.tab'), os.join_path(dir, 'b.tab'),
		os.join_path(dir, 'c.tab')]

	partition_file([2, 1, 1], input, outs, true)!

	mut seen := map[string]bool{}
	mut total := 0
	for out in outs {
		lines := os.read_lines(out)!
		assert lines[..3] == test_header
		for row in lines[3..] {
			assert row !in seen
			seen[row] = true
			total++
		}
	}
	assert total == 30
	assert seen.len == 30
}

fn test_output_count_mismatch_returns_error() ! {
	dir := make_test_dir('mismatch')!
	defer { os.rmdir_all(dir) or {} }
	input := make_fixture(dir, 9)!
	out := os.join_path(dir, 'only_one.tab')

	partition_file([2, 1], input, [out], false) or {
		assert err.msg().contains('does not match')
		assert !os.exists(out)
		return
	}
	assert false, 'expected an error for mismatched output count'
}

fn test_bad_partition_sizes_returns_error() ! {
	dir := make_test_dir('badsizes')!
	defer { os.rmdir_all(dir) or {} }
	input := make_fixture(dir, 9)!

	partition_file([1], input, [os.join_path(dir, 'a.tab')], false) or {
		assert err.msg().contains('two or three')
		return
	}
	assert false, 'expected an error for a single partition'
}

fn test_unsupported_file_type_returns_error() ! {
	dir := make_test_dir('badtype')!
	defer { os.rmdir_all(dir) or {} }
	path := os.join_path(dir, 'junk.txt')
	os.write_lines(path, ['not', 'an', 'orange', 'file'])!
	outs := [os.join_path(dir, 'a.tab'), os.join_path(dir, 'b.tab')]
	dump(vhammll2.file_type(path))
	partition_file([1, 1], path, outs, false) or {
		assert err.msg().contains('is not supported in partition_file()')
		assert err.msg().contains(path)
		return
	}
	assert false, 'expected an error for a file type that is not supported'
}

fn test_too_few_rows_returns_error() ! {
	dir := make_test_dir('fewrows')!
	defer { os.rmdir_all(dir) or {} }
	input := make_fixture(dir, 2)!
	outs := [os.join_path(dir, 'a.tab'), os.join_path(dir, 'b.tab'),
		os.join_path(dir, 'c.tab')]

	partition_file([3, 1, 1], input, outs, false) or {
		assert err.msg().contains('too few data rows')
		return
	}
	assert false, 'expected an error when rows < sum of partition sizes'
}


