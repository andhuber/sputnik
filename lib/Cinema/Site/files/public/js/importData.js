function updateDB() {
	alert('Datenbank Update startet ...');
	
	var url = $.appBaseUrl + "members/admin/updatedb";
	$.ajax({
		url: url
		}).complete(function(data) {
			formatLog(data.responseJSON);
	});
}

function formatLog(text) {
	var log = $('#updateLog').empty();
	var log_arr = text.match(/^ERROR:.*$/gm);
	if(log_arr && log_arr.length > 0) {
		formatErrorLog(log, log_arr);
	} else {
		formatSuccessLog(log, text);
	}
}

function formatSuccessLog(div, text) {
	div.text(text).css('color', 'black');
	alert('Datenbank Update erfolgreich abgeschlossen');
}

function formatErrorLog(div, log_arr) {
	for(var i = 0; i < log_arr.length; i++) {
		var line = $('<div>').text(log_arr[i]);
		div.append(line);
	}
	div.css('color', 'red');
	alert("Fehler beim Import! Details unten.");
}