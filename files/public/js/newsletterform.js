function subscribeNewsletter() {
	var url = $.appBaseUrl + 'newsletter/subscribe';
	var item = { 
			'n_email': $('#EMAIL').val(),
	};
	sendNewsletterRequest(url, item);
	return false;
}

function unsubscribeNewsletter() {
	var url = $.appBaseUrl + 'newsletter/unsubscribe';
	var item = { 
			'n_email': $('#EMAIL').val(),
	};
	sendNewsletterRequest(url, item);
	return false;
}

function sendNewsletterRequest(url, item) {
	$.ajax({
		url: url,
		type: 'POST',
		data: JSON.stringify(item),
		dataType: 'json',
		contentType: 'application/json'
		}).success(function(jqXHR) {
			console.log('contact request submitted, success callback');
			alert('Vielen Dank für Ihre Nachricht');
			$('.errorfield').empty();
			$('#newsletterform').find("input[type=text], input[type=email], textarea").val("");
		}).fail(function(jqXHR) {
			console.log('contact request submitted, error callback');
			if (jqXHR.status == 400) {
				var errmsg = jqXHR.responseJSON['messages'];
				$('.errorfield').empty();
				for (var val in errmsg) {
					if (errmsg.hasOwnProperty(val)) {
						$('#error_' + val).text(errmsg[val]);
					};
				};
			}
			else {
				alert("Leider ist beim Speichern der Anfrage ein Fehler aufgetreten. Bitte versuchen Sie es später" +
					" noch einmal oder schreiben Sie uns eine Mail an die unten angegebene Adresse.\n\n" +
					"Vielen Dank.");
			}
	});
}
