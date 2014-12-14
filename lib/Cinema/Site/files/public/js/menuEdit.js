function saveFooter() {
	var data = {
		name : "footer",
		list : $("#foot-active-pages").sortable('toArray')
	};
	var url = $.appBaseUrl + "members/menu/footer";
	$.ajax({
		url: url,
		type: 'PUT',
		data: JSON.stringify(data),
		dataType: 'json'
		}).success(function(data) {
			alert('Footer-Menü gespeichert');
			location.reload();
		}).fail(function(jqXHR) {
			console.log('function save, error callback');
			alert("Fehler beim Speichern des Footer-Menüs \n"
					+ "(HTTP " + jqXHR.status + ": " + jqXHR.responseText + ")");
	});
}

$(function() {
  $( "#foot-active-pages, #foot-inactive-pages" ).sortable({
    connectWith: ".connectedSortable",
    items: "li:not(.nav-header)"
  }).disableSelection();
});
