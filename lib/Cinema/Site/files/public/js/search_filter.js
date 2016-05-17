// fri(5) - mon(1) -> end date is following thursday, tue(2) - thu(4) -> end date is thursday after that
function calculateNextThursday() {
	var indexOfThursday = 4;
	var dateTemp = new Date();
	var date = new Date(dateTemp.getFullYear(), dateTemp.getMonth(), dateTemp.getDate(), 0, 0, 0, 0);
	// sunday or monday
	if(date.getDay() <= 1) {
		date.setDate(date.getDate() + (indexOfThursday - date.getDay()));
	} 
	// tuesday, wednesday or thursday
	else if(date.getDay() >= 2 && date.getDay() <= indexOfThursday) {
		date.setDate(date.getDate() + (indexOfThursday - date.getDay()) + 7);
	}
	// friday or saturday
	else {
		date.setDate(date.getDate() + 7 - (date.getDay() - indexOfThursday));
	}
	return date;
}

$(function() {
	$('#filterDate').text('Kein Datum ausgewählt');
	var nowTemp = new Date();
	var now = new Date(nowTemp.getFullYear(), nowTemp.getMonth(), nowTemp.getDate(), 0, 0, 0, 0);
	var thursday = calculateNextThursday();
	
	$('#tab-panel1').fdatepicker({
		format: 'dd.mm.yyyy',
		disableDblClickSelection: true,
		onRender: function (date) {
			var disableDate = date.valueOf() < now.valueOf() || date.valueOf() >= thursday.valueOf();
			return disableDate ? 'disabled' : '';
		}
	}).on('changeDate', function(ev) {
		filterDate(ev.date);	
	});
	
	$('#search_filters > .tabs a').click(function() {
		$('.movie').show();
		$('#filterDate').text('Kein Datum ausgewählt');
		$('.content a').removeClass('active');
	});
	
	$('#panel2 > .option').click(function(event) {
		markOptionAsActive(event.target);
	});
	
	$('#panel3 > .option').click(function(event) {
		markOptionAsActive(event.target);
	});
});

function markOptionAsActive(option) {
	$(option.parentElement).children('.option').removeClass('active');
	$(option).addClass('active');
}

function filterDate(date) {
	$('#filterDate').text(date.toLocaleDateString());
	$.ajax({
	  url: $.appBaseUrl + 'program/movies',
	  type: 'POST',
	  data: {
		  'date': date.valueOf()
	  }
	}).done(function(data) {
		$('.movie').hide();
		for(id in data.ids) {
			$('.movie[data-id=' + data.ids[id] + ']').show();
		}
	});
}

$('.clear_filter_date').click(function() {
	$('#filterDate').text('Kein Datum ausgewählt');
	$('.movie').show();
});

$('.clear_filter').click(function(event) {
	$(event.target).parent().siblings('.option').removeClass('active');
	$('.movie').show();
});

$('#df').click(function() {
	$('.movie').show();
	$('.movie').not($('.movie[data-version*="D"]')).hide();
});

$('#ov').click(function() {
	$('.movie').show();
	$('.movie').not($('.movie[data-version*="OV"]')).hide();
});

$('#omu').click(function() {
	$('.movie').show();
	$('.movie').not($('.movie[data-version*="OmU"]')).hide();
});

$('#omeu').click(function() {
	$('.movie').show();
	// sometimes OmeU is encoded as OVenglUT
	$('.movie').not($('.movie[data-version*="OmeU"]')).hide();
	$('.movie[data-version*="eng"]').show();
});

$('#german').click(function() {
	$('.movie').show();
	$('.movie').not($('.movie[data-language*="Deutsch"]')).hide();
});

$('#english').click(function() {
	$('.movie').show();
	$('.movie').not($('.movie[data-language*="Englisch"]')).hide();
});

$('#french').click(function() {
	$('.movie').show();
	$('.movie[data-language!="Französisch"]').hide();
});

$('#other').click(function() {
	$('.movie').show();
	$('.movie[data-language="Deutsch"]').hide();
	$('.movie[data-language="Englisch"]').hide();
	$('.movie[data-language="Französisch"]').hide();
});

