$('.clear_filter').click(function() {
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
	$('.movie[data-language!="Deutsch"]').hide();
});

$('#english').click(function() {
	$('.movie').show();
	$('.movie[data-language!="Englisch"]').hide();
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

