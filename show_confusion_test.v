module vhammll2

fn test_format_confusion_cell() {
	assert format_confusion_cell(0) == '0'
	assert format_confusion_cell(9) == '9'
	assert format_confusion_cell(49) == '49'
	assert format_confusion_cell(227) == '227'
	assert format_confusion_cell(12345) == '12345'
	assert format_confusion_cell(12.5) == '12.5'
	assert format_confusion_cell(0.333333) == '0.3'
}
