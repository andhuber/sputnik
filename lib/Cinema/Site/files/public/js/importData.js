function updateDB() {
	alert('Datenbank Update startet ...');
	
	var url = $.appBaseUrl + "members/admin/updatedb";
	$.ajax({
		url: url
		}).success(function(data) {
			$('#updateLog').text(data);
			alert('Datenbank Update abgeschlossen');
	}).error(function(data) {
		$('#updateLog').text(data); 
	});
}
