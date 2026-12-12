module vhammll2

import math

// ---------- helpers ----------

// 8 instances, 3 classes:
//   actual:   A A A B B B C C
//   inferred: A A B B B C C C
// per class (one-vs-rest):
//   A: tp=2 fp=0 fn=1 -> P=1,   R=2/3, F1=0.8
//   B: tp=2 fp=1 fn=1 -> P=2/3, R=2/3, F1=2/3
//   C: tp=2 fp=1 fn=0 -> P=2/3, R=1,   F1=0.8
fn multiclass_result() CrossVerifyResult {
	mut r := CrossVerifyResult{}
	r.classes = ['A', 'B', 'C']
	r.class_counts = {
		'A': 3
		'B': 3
		'C': 2
	}
	r.actual_classes = ['A', 'A', 'A', 'B', 'B', 'B', 'C', 'C']
	r.inferred_classes = ['A', 'A', 'B', 'B', 'B', 'C', 'C', 'C']
	r.correct_inferences = {
		'A': 2
		'B': 2
		'C': 2
	}
	r.incorrect_inferences = {
		'A': 1
		'B': 1
		'C': 0
	}
	return r
}

// ---------- wt_avg ----------

fn test_wt_avg() ? {
	assert wt_avg([0.0], [1]) == 0.0
	assert wt_avg([1.0, 2.0, 3.0], [3, 2, 1]) == 10.0 / 6
}

fn test_wt_avg_equal_weights_is_mean() {
	assert close(wt_avg([1.0, 2.0, 3.0], [1, 1, 1]), 2.0)
}

fn test_wt_avg_single_class_weight() {
	// all weight on one value
	assert close(wt_avg([0.25, 0.9], [0, 4]), 0.9)
	// weights scale-invariant
	assert close(wt_avg([0.2, 0.8], [1, 3]), wt_avg([0.2, 0.8], [10, 30]))
}

// ---------- append_metric ----------

fn test_append_metric() {
	mut m := Metrics{}
	m.append_metric(0.5, 0.6, 0.7)
	assert m.precision == [0.5]
	assert m.recall == [0.6]
	assert m.f1_score == [0.7]
	ret := m.append_metric(0.1, 0.2, 0.3)
	assert m.precision == [0.5, 0.1]
	assert m.recall == [0.6, 0.2]
	assert m.f1_score == [0.7, 0.3]
	// the returned Metrics reflects the appended values
	assert ret.precision.len == 2
	assert ret.recall.len == 2
	assert ret.f1_score.len == 2
}

// ---------- avg_metrics ----------

fn test_avg_metrics() {
	mut m := Metrics{
		precision:        [1.0, 0.5]
		recall:           [0.5, 1.0]
		f1_score:         [0.6, 0.8]
		class_counts_int: [3, 1]
	}
	m.avg_metrics()
	assert m.avg_type == ['macro', 'weighted']
	assert m.avg_precision.len == 2
	assert m.avg_recall.len == 2
	assert m.avg_f1_score.len == 2
	// macro
	assert close(m.avg_precision[0], 0.75)
	assert close(m.avg_recall[0], 0.75)
	assert close(m.avg_f1_score[0], 0.7)
	// weighted by class counts 3:1
	assert close(m.avg_precision[1], (1.0 * 3 + 0.5 * 1) / 4)
	assert close(m.avg_recall[1], (0.5 * 3 + 1.0 * 1) / 4)
	assert close(m.avg_f1_score[1], (0.6 * 3 + 0.8 * 1) / 4)
	// balanced accuracy is the macro recall expressed as a percentage
	assert close(m.balanced_accuracy, 75.0)
}

// ---------- get_multiclass_stats ----------

fn test_get_multiclass_stats() {
	r := multiclass_result()
	pa, ra, fa := get_multiclass_stats('A', r)
	assert close(pa, 1.0)
	assert close(ra, 2.0 / 3)
	assert close(fa, 0.8)

	pb, rb, fb := get_multiclass_stats('B', r)
	assert close(pb, 2.0 / 3)
	assert close(rb, 2.0 / 3)
	assert close(fb, 2.0 / 3)

	pc, rc, fc := get_multiclass_stats('C', r)
	assert close(pc, 2.0 / 3)
	assert close(rc, 1.0)
	assert close(fc, 0.8)
}

fn test_get_multiclass_stats_perfect() {
	mut r := CrossVerifyResult{}
	r.actual_classes = ['x', 'y', 'x']
	r.inferred_classes = ['x', 'y', 'x']
	p, rc, f := get_multiclass_stats('x', r)
	assert close(p, 1.0)
	assert close(rc, 1.0)
	assert close(f, 1.0)
}

fn test_get_multiclass_stats_class_never_predicted_or_present() {
	r := multiclass_result()
	// tp + fp == 0 and tp + fn == 0, so each ratio is 0/0
	p, rc, f := get_multiclass_stats('Z', r)
	assert math.is_nan(p)
	assert math.is_nan(rc)
	assert math.is_nan(f)
}

fn test_get_multiclass_stats_never_correct() {
	mut r := CrossVerifyResult{}
	r.actual_classes = ['x', 'y']
	r.inferred_classes = ['y', 'x']
	p, rc, f := get_multiclass_stats('x', r)
	assert p == 0.0
	assert rc == 0.0
	assert math.is_nan(f) // 2*0*0/(0+0)
}

// ---------- get_metrics ----------

fn test_get_metrics() {
	m := get_metrics(multiclass_result())
	assert m.class_counts_int == [3, 3, 2]
	assert m.correct_counts == [2, 2, 2]
	assert m.incorrect_counts == [1, 1, 0]

	assert m.precision.len == 3
	assert close(m.precision[0], 1.0)
	assert close(m.precision[1], 2.0 / 3)
	assert close(m.precision[2], 2.0 / 3)
	assert close(m.recall[0], 2.0 / 3)
	assert close(m.recall[1], 2.0 / 3)
	assert close(m.recall[2], 1.0)
	assert close(m.f1_score[0], 0.8)
	assert close(m.f1_score[1], 2.0 / 3)
	assert close(m.f1_score[2], 0.8)

	assert m.avg_type == ['macro', 'weighted']
	// macro averages
	assert close(m.avg_precision[0], 7.0 / 9)
	assert close(m.avg_recall[0], 7.0 / 9)
	assert close(m.avg_f1_score[0], 34.0 / 45)
	// weighted averages (class counts 3, 3, 2; total 8)
	assert close(m.avg_precision[1], 19.0 / 24)
	assert close(m.avg_recall[1], 0.75)
	assert close(m.avg_f1_score[1], 0.75)
	// balanced accuracy = macro recall, as a percentage
	assert close(m.balanced_accuracy, 700.0 / 9)
}

// ---------- mcc ----------

fn test_mcc() {
	assert mcc(95, 0, 5, 0) == 0.0
	assert mcc(90, 1, 4, 5) == 0.13524203070138519
	assert mcc(6, 3, 1, 2) == 0.47809144373375745
	assert mcc(0, 5, 0, 95) == 0.0
	assert mcc(15, 782, 9, 10) == 0.6003804231419032
	// reversing the true positive class
	assert mcc(782, 15, 10, 9) == 0.6003804231419032
	// with floating point values
	assert math.veryclose(mcc(8.6, 783.1, 7.9, 16.4), 0.4089497479969868)
}

fn test_mcc_extremes() {
	// perfect classification
	assert close(mcc(10, 10, 0, 0), 1.0)
	// perfectly wrong classification
	assert close(mcc(0, 0, 10, 10), -1.0)
	// no better than chance
	assert close(mcc(5, 5, 5, 5), 0.0)
	// any zero marginal gives 0.0 rather than a division by zero
	assert mcc(0, 0, 0, 0) == 0.0
	assert mcc(0, 10, 0, 10) == 0.0
	assert mcc(10, 0, 10, 0) == 0.0
}

// ---------- get_binary_stats ----------

fn test_get_binary_stats() {
	mut r := CrossVerifyResult{}
	r.pos_neg_classes = ['P', 'N']
	r.correct_inferences = {
		'P': 40
		'N': 45
	}
	r.incorrect_inferences = {
		'P': 10 // positives wrongly inferred as negative -> false negatives
		'N': 5 // negatives wrongly inferred as positive -> false positives
	}
	r.correct_count = 85
	r.total_count = 100

	bm := get_binary_stats(r)
	assert bm.t_p == 40
	assert bm.t_n == 45
	assert bm.f_n == 10
	assert bm.f_p == 5
	assert close(bm.raw_acc, 85.0)
	assert close(bm.sens, 0.8)
	assert close(bm.spec, 0.9)
	assert close(bm.ppv, 40.0 / 45)
	assert close(bm.npv, 45.0 / 55)
	assert close(bm.f1_score_binary, 40.0 / 47.5)
	assert close(bm.bal_acc, 85.0)
	assert close(bm.mcc, (40.0 * 45 - 5 * 10) / math.sqrt(45.0 * 50 * 50 * 55))
}

fn test_get_binary_stats_swapped_positive_class() {
	mut r := CrossVerifyResult{}
	r.pos_neg_classes = ['N', 'P']
	r.correct_inferences = {
		'P': 40
		'N': 45
	}
	r.incorrect_inferences = {
		'P': 10
		'N': 5
	}
	r.correct_count = 85
	r.total_count = 100

	bm := get_binary_stats(r)
	assert bm.t_p == 45
	assert bm.t_n == 40
	assert bm.f_n == 5
	assert bm.f_p == 10
	// balanced accuracy and MCC don't depend on which class is positive
	assert close(bm.bal_acc, 85.0)
	assert close(bm.mcc, mcc(40, 45, 5, 10))
	assert close(bm.sens, 0.9)
	assert close(bm.spec, 0.8)
}

fn test_get_binary_stats_perfect() {
	mut r := CrossVerifyResult{}
	r.pos_neg_classes = ['P', 'N']
	r.correct_inferences = {
		'P': 5
		'N': 15
	}
	r.incorrect_inferences = {
		'P': 0
		'N': 0
	}
	r.correct_count = 20
	r.total_count = 20
	bm := get_binary_stats(r)
	assert close(bm.raw_acc, 100.0)
	assert close(bm.bal_acc, 100.0)
	assert close(bm.sens, 1.0)
	assert close(bm.spec, 1.0)
	assert close(bm.ppv, 1.0)
	assert close(bm.npv, 1.0)
	assert close(bm.f1_score_binary, 1.0)
	assert close(bm.mcc, 1.0)
}

// ---------- get_pos_neg_classes ----------

fn test_get_pos_neg_classes_default_is_minority() {
	ds := Dataset{
		Class: Class{
			class_counts: {
				'a': 10
				'b': 5
			}
		}
	}
	assert get_pos_neg_classes(ds) == ['b', 'a']
}

fn test_get_pos_neg_classes_default_minority_first_key() {
	ds := Dataset{
		Class: Class{
			class_counts: {
				'a': 5
				'b': 10
			}
		}
	}
	assert get_pos_neg_classes(ds) == ['a', 'b']
}

fn test_get_pos_neg_classes_equal_counts() {
	// with a tie, the first key is the positive class
	ds := Dataset{
		Class: Class{
			class_counts: {
				'a': 7
				'b': 7
			}
		}
	}
	assert get_pos_neg_classes(ds) == ['a', 'b']
}

fn test_get_pos_neg_classes_user_specified() {
	// the specified class is positive even when it's the majority
	ds := Dataset{
		LoadOptions: LoadOptions{
			positive_class: 'a'
		}
		Class:       Class{
			class_counts: {
				'a': 10
				'b': 5
			}
		}
	}
	assert get_pos_neg_classes(ds) == ['a', 'b']

	ds2 := Dataset{
		LoadOptions: LoadOptions{
			positive_class: 'b'
		}
		Class:       Class{
			class_counts: {
				'a': 10
				'b': 5
			}
		}
	}
	assert get_pos_neg_classes(ds2) == ['b', 'a']
}

fn test_get_pos_neg_classes_not_binary() {
	// more than two classes: no negative class is determined
	ds := Dataset{
		Class: Class{
			class_counts: {
				'a': 1
				'b': 2
				'c': 3
			}
		}
	}
	assert get_pos_neg_classes(ds) == ['', '']

	ds2 := Dataset{
		LoadOptions: LoadOptions{
			positive_class: 'a'
		}
		Class:       Class{
			class_counts: {
				'a': 1
				'b': 2
				'c': 3
			}
		}
	}
	assert get_pos_neg_classes(ds2) == ['a', '']
}
