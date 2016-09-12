var editPanel;
var previewPanel;
var currentId = 0;

var converter;
var editor;
var sortOrderTimer;
var sortOrderTimeout = 2000;

$( document ).ready(function() {
	editPanel = $('#editor');
	previewPanel = null;
	converter = new Markdown.Converter();
	editor = new Markdown.Editor(converter);
	editor.run();
	hideImageButtons();
});

function hideImageButtons() {
	$('#wmd-image-button').css('display','none');
	$('#wmd-imageDB-button').css('display','none');
}

function showPreviewNew() {
	if (previewPanel != null) {
		alert('Bitte aktuellen Eintrag erst speichern oder abbrechen');
		return;
	}
	clearPreview();
	previewPanel = $('#preview-new');
	editPanel.appendTo( previewPanel );
	editPanel.show();
	previewPanel.show();
	editPanel.slideDown(300);
	$('#new-movie-preview').slideUp(100);
	currentId = 0;
}

function cancel() {
	editPanel.slideUp(300);
	$('#new-movie-preview').slideDown(100);
	$('#preview-new').slideUp(300);
	previewPanel = null;
	currentId = 0;
}

function publishEntry(id) {
	var doPublish = 1;
	var pubIcon = $('#ad' + id.toString() + ' i')[0];
	if ( pubIcon.getAttribute('class') === 'fi-check') {
		doPublish = 0;
	}
	var url = $.appBaseUrl + 'members/program/coming-soon/' + id.toString() + '/publish/' + doPublish;
	$.ajax({
		url: url, 
		type: 'PUT',
		dataType: 'json',
		contentType: 'application/json'
		}).success(function(data) {
			var linkTitle = $('#ad' + id.toString() + ' a')[0];
			if ( doPublish === 0 ) {
				pubIcon.setAttribute('class', 'fi-x-circle');
				linkTitle.setAttribute('title', 'Versteckt');
			}
			else {
				pubIcon.setAttribute('class', 'fi-check');
				linkTitle.setAttribute('title', 'Veröffentlicht');
			}
		}).fail(function(jqXHR) {
			console.log('function publish, error callback');
			alert("Fehler beim Ändern der Sichtbarkeit des Eintrages \n"
					+ "(HTTP " + jqXHR.status + ": " + jqXHR.responseText + ")");
		});
}

function clearPreview() {
	$('#editor input').val('');
	$('#wmd-input').val('');
	$('.adm-error-input, .adm-error').empty();
	$('#imageEditor').hide();
	removeImagePreview();
}

function getEntryData(id) {
	$.ajax({
		url: $.appBaseUrl + 'members/program/coming-soon/' + id.toString(), 
		dataType: 'json'
		}).success(function(data) {
			$('#e-title').val(data['title']);
			$('#e-date').val(data['date']);
			$('#e-lang').val(data['lang']);
			$('#wmd-input').val(data['description']);
			$('#e-link').val(data['link_url']);
			if(data['image_id'] && data['image_id'] > 0) {
				$('#e-image-id').val(data['image_id']);
				$('#e-image').val('');
				createThumbUrl(data['image_id']);
			} else {
				$('#e-image').val(data['image_url']);
				$('#e-image-id').val('');
				addImagePreview(data['image_url']);
			}
			prepareEditor(data);
			
		}).fail(function(jqXHR) {
			console.log('function get data, error callback');
			alert("Fehler beim Laden des Eintrages \n"
					+ "(HTTP " + jqXHR.status + ": " + jqXHR.responseText + ")");
		});
}

function prepareEditor(data) {
	// show given content in input textarea 
	var wmdInput  = $('#wmd-input');
	wmdInput.val(toMarkdown(wmdInput.val()));
	$('#markdown-wrapper').css('display', 'block');
  	editor.refreshPreview();
}

function save() {
	var item = {};
    item['title'] = $('#e-title').val();
    item['date'] = $('#e-date').val();
    item['lang'] = $('#e-lang').val();
    item['description'] = converter.makeHtml($('#wmd-input').val());
    item['image_url'] = $('#e-image').val();
    item['link_url'] = $('#e-link').val();
    item['image_id'] = $('#e-image-id').val();
    
	var method = 'POST';
	var url = $.appBaseUrl + 'members/program/coming-soon';
	if (currentId != 0) {
		url += '/' + currentId;
		method = 'PUT';
	}
	
	$.ajax({
		url: url,
		type: method,
		data: JSON.stringify(item),
		dataType: 'json',
		contentType: 'application/json'
		}).success(function(jqXHR) {
			console.log('function save, success callback');
			alert('Eintrag erfolgreich gespeichert');
			editPanel.slideUp(400);
	    	$('#new-movie-preview').slideDown(100);
			editPanel.remove();
			location.reload();
		}).fail(function(jqXHR) {
			console.log('function save, error callback');
			if (jqXHR.status == 400) {
				var errmsg = jqXHR.responseJSON['messages'];
				$('.adm-error-input, .adm-error').empty();
				for (var key in errmsg) {
					if (errmsg.hasOwnProperty(key)) {
						$('#error_' + key).text(errmsg[key]);
					}
				}
			}
			else {
				alert("Fehler beim Speichern des Eintrages \n"
						+ "(HTTP " + jqXHR.status + ": " + jqXHR.responseText + ")");
			}
	});
}

function addImagePreview(thumbUrl) {
	if(typeof thumbUrl != 'undefined' && thumbUrl != null) {
		// set new image preview
		var target = $('#imagePreview').empty();
		var newImg = document.createElement('img');
		newImg.src = thumbUrl;
		target.append( newImg );
	}
}

function removeImagePreview(url) {	
	$('#e-image').val('');
	$('#e-image-id').val('');
	$('#imagePreview').empty().append('<p class="text-center"><br/><i>Kein Bild vorhanden</i></p>');
}

function deleteEntry(id) {
	if ( id == currentId ) {
		// dont delete while this is open
		alert('Bitte aktuellen Eintrag erst speichern oder abbrechen');
		return;
	}
	var entry = $('#ad' + id.toString() );
	if ( ! entry[0] ) return;
	var text = entry.text().trim();
	
	if ( confirm("Diesen Eintrag wirklich löschen?\n\n" + text) ) {
		
		$.ajax({
			url: $.appBaseUrl + 'members/program/coming-soon/' + id, 
			type: 'DELETE',
			dataType: 'json'
			}).success(function(data) {
				alert('Eintrag erfolgreich gelöscht');
				entry.remove();
			}).fail(function(jqXHR) {
				console.log('function save, error callback');
				alert("Fehler beim Löschen des Eintrages \n"
						+ "(HTTP " + jqXHR.status + ": " + jqXHR.responseText + ")");
			});
	}
}

function editEntry(id) {
	if (previewPanel != null) {
		alert('Bitte aktuellen Eintrag erst speichern oder abbrechen');
		return;
	}
	clearPreview();
	currentId = id;
	getEntryData(id);
	
	previewPanel = $('#edit' + id.toString());
	editPanel.appendTo( previewPanel );
	editPanel.slideDown(300);
}

function loadImagesFromDb() {
	$.ajax({
		url: $.appBaseUrl + 'members/cms/images',
		dataType: 'json'
		}).success(function(data) {
			var imgDisplay = $('#imageDisplay');
		    imgDisplay.empty();
			if(data.length > 0) {
				$('#img-md').css('display', 'block');
				$.each(data, function(key, value) {
					var src = '/thumb/' + value;
		  	  		var img = $('<img />').attr({ 
		  	            'src': src
		  	        });
		  	        var label = $('<label>').attr({
		  	        	'for': 'img-' + key
		  	        });
		  	  		var radio = $('<input>').attr({
		  	  			'id': 'img-' + key, 
		  	            'type': 'radio',
		  	            'value': value,
		  	            'name': 'imgSelection'
		  	        });
		  	        var li = $('<li>').append( radio, '<br>', label.append(img) );
		  	  		imgDisplay.prepend(li);
				});
			} 
			else {
				// hide button, show infotext only
				$('#img-md').css('display', 'none');
				var paragraph = $('<p>');
				paragraph.text('Momentan sind keine Bilder auf dem Server. Bitte laden Sie Bilder hoch!');
				$('#imageDisplay').prepend(paragraph);
			}
		});
}

function includeDbImage() {
	var selected = $('#imageDisplay').find('input[name=imgSelection]:checked');
	if(selected.length == 0) {
		alert('Bitte wählen Sie ein Bild aus!');
	}
	else {
		var img = selected.val();
		$('#imageDbModal').foundation('reveal', 'close');
		$('#e-image').val('');
		$('#e-image-id').val(img);
		createThumbUrl(img);
	}
}

function createThumbUrl(img) {
	if (!window.location.origin) {
		 window.location.origin = window.location.protocol + '//' + window.location.host;
	}
	addImagePreview(window.location.origin + '/thumb/' + img);
}

function includeExternImage() {
	var url = $('#imageExternUrl').val();
	if ( url.length > 5 ) {
		if (! url.indexOf('http') == 0 ) {
			url = 'http://' + url;
		}
		$('#imageExternModal').foundation('reveal', 'close');
		$('#e-image').val(url);
		$('#e-image-id').val('');
		addImagePreview(url);
	}
}

function clearExternImageModal() {
	$('#imageExternUrl').val('');
}

function showImageUpload() {
	$('#imageEditor').slideDown(200);
}

function saveSortOrder(order) {
	var order = $('#preview-list').sortable('toArray');
	for (var i = 0; i < order.length; ++i) {
		order[i] = order[i].substring(2);
	}

	var method = 'POST';
	var url = $.appBaseUrl + 'members/program/coming-soon/order';
	$.ajax({
		url: url,
		type: method,
		data: JSON.stringify(order),
		dataType: 'json',
		contentType: 'application/json'
	}).success(function (jqXHR) {
		console.log('function save new order, success callback');
	}).fail(function (jqXHR) {
		console.log('function save new order, error callback');
	});
}

function moveEntry(id, direction) {
	// if valid move clear old timeout
	if (sortOrderTimer) clearTimeout(sortOrderTimer);
	sortOrderTimer = null;
	// reorder now...
	var item = $('#preview-list').find('#ad' + id);
	var after;
	if (direction < 0) {
		item.insertBefore(item.prev());
	}
	else {
		item.insertAfter(item.next());
	}
	// set new Timeout for saving
	sortOrderTimer = setTimeout(saveSortOrder, sortOrderTimeout);
}


$(function() {
	$('#preview-list').sortable({
		update: function(event, ui) {
			saveSortOrder();
		}
	});
});