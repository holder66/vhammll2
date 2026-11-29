
module vhammll2

// evaluate_class_prevalence_imbalance takes the dataset’s per-class counts and divides the smallest by the largest. It returns true if that ratio is at or below opts.balance_prevalences_threshold. For example, with counts of 10 and 100 and a threshold of 0.5, the ratio is 0.1, so the dataset counts as imbalanced.
fn evaluate_class_prevalence_imbalance(ds Dataset, opts Options) bool {
	class_counts_array := ds.class_counts.values()
	return f64(array_min(class_counts_array)) / array_max(class_counts_array) <= opts.balance_prevalences_threshold 
}

// balance_prevalences is a thin wrapper. It calls the mapping version, discards the index mapping, and returns the balanced dataset. 
fn balance_prevalences(mut ds Dataset, threshold f64) Dataset {
	ds, _ = balance_prevalences_with_mapping(mut ds, threshold)
	return ds
}

// balance_prevalences_with_mapping balances class prevalences and also returns
// a mapping slice where mapping[balanced_idx] = original_idx, so callers can
// trace each balanced instance back to the original dataset row it came from.

// The function works in these steps:
// 1.	Saves the original counts. It clones class_counts into pre_balance_prevalences_class_counts.
// 2.	Transposes the data. ds.data appears to be stored column-wise, one array per attribute. Transposing gives row-wise instances, which are easier to copy.
// 3.	Computes initial multipliers. For each class, the multiplier is (total − count) / count using integer division. This is roughly how many times the class would have to be repeated to match the combined size of all the others. A result of 0 becomes 1, so the largest class is never removed.
// 4.	Increases multipliers until balanced. The loop computes count × multiplier for each class. It stops once min/max is at least threshold. Otherwise it adds 1 to the multiplier of every class that currently has the minimum scaled count.
// 5.	Builds a class-to-multiplier map. It pairs the multipliers with the class keys by position. This assumes class_counts.values() and the map iterate in the same order, which holds for V maps unless they are modified.
// 6.	Collects row indices per class. idxs_match(ds.class_values, key) finds the rows of each class. 
// 7.	Replicates rows. For each class, it appends that class’s rows to new_data multiplier times. It records each source row index in mapping, so mapping[balanced_idx] = original_idx.
// 8.	Rebuilds the dataset. It transposes back to columns and re-derives class_values and class_counts. It also recomputes useful_continuous_attributes and useful_discrete_attributes, since duplication changes the statistics.
// 9.	Returns the dataset and the mapping.
fn balance_prevalences_with_mapping(mut ds Dataset, threshold f64) (Dataset, []int) {
	ds.pre_balance_prevalences_class_counts = ds.class_counts.clone()
	mut transposed_data := transpose(ds.data)
	mut new_class_counts_array := ds.class_counts.values()
	mut multipliers := ([]int{len: new_class_counts_array.len, init: (array_sum(new_class_counts_array) - new_class_counts_array[index]) / new_class_counts_array[index]}).map(if it == 0 {
		1
	} else {
		it
	})
	for {
		new_class_counts_array = array_multiply(ds.class_counts.values(), multipliers)
		if (f64(array_min(new_class_counts_array)) / f64(array_max(new_class_counts_array))) >= threshold {
			break
		}
		for i in 0 .. multipliers.len {
			if new_class_counts_array[i] == array_min(new_class_counts_array) {
				multipliers[i] += 1
			}
		}
	}
	mut multipliers_map := ds.class_counts.clone()
	mut i := 0
	for key, _ in multipliers_map {
		multipliers_map[key] = multipliers[i]
		i += 1
	}
	mut new_class_data_indices_map := map[string][]int{}
	for key, _ in multipliers_map {
		new_class_data_indices_map[key] = idxs_match(ds.class_values, key)
	}
	// for _, mut val in new_class_data_indices_map {
	// 	val.delete(0)
	// }
	mut new_data := [][]string{}
	mut mapping := []int{}
	for class, multiplier in multipliers_map {
		for _ in 0 .. multiplier {
			for idx in new_class_data_indices_map[class] {
				new_data << transposed_data[idx]
				mapping << idx
			}
		}
	}
	ds.data = transpose(new_data)
	ds.class_values = ds.data[ds.attribute_names.index(ds.class_name)]
	ds.class_counts = element_counts(ds.class_values)
	ds.useful_continuous_attributes = get_useful_continuous_attributes(ds)
	ds.useful_discrete_attributes = get_useful_discrete_attributes(ds)
	return ds, mapping
}
