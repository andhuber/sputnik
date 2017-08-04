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

	var datePicker = $('#tab-panel1-span').fdatepicker({
		format: 'dd.mm.yyyy',
		disableDblClickSelection: true,
		onRender: function (date) {
			var disableDate = date.valueOf() < now.valueOf() || date.valueOf() >= thursday.valueOf();
			return disableDate ? 'disabled' : '';
		}
	}).on('changeDate', function(ev) {
		filterDate(ev.date);	
	});

	$('#tab-panel1').click(function(event) {
		datePicker.fdatepicker('show')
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
	    var movies = $('.movie');
		movies.hide();
		for(var id in data.ids) {
		    if (data.ids.hasOwnProperty(id)) movies.filter('[data-id=' + data.ids[id] + ']').show();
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
	var movies = $('.movie');
	movies.show();
	movies.not('[data-version*="D"]').hide();
});

$('#ov').click(function() {
	var movies = $('.movie');
	movies.show();
	movies.not('[data-version*="OV"]').hide();
});

$('#omu').click(function() {
	var movies = $('.movie');
	movies.show();
	movies.not('[data-version*="OmU"]').hide();
});

$('#omeu').click(function() {
	var movies = $('.movie');
	movies.show();
	// sometimes OmeU is encoded as OVenglUT / OmenglUt
	movies.not('[data-version*="OmeU"]').hide();
	movies.filter('[data-version*="eng"]').show();
});

$('#german').click(function() {
	var movies = $('.movie');
	movies.show();
	movies.not('[data-language*="Deutsch"]').hide();
});

$('#english').click(function() {
	var movies = $('.movie');
	movies.show();
	movies.not('[data-language*="Englisch"]').hide();
});

$('#french').click(function() {
    var movies = $('.movie');
    movies.show();
    movies.not('[data-language*="Französisch"]').hide();
});

$('#other').click(function() {
    var movies = $('.movie');
    movies.show();
	movies.filter('[data-language="Deutsch"]').hide();
    movies.filter('[data-language="Englisch"]').hide();
    movies.filter('[data-language="Französisch"]').hide();
});

