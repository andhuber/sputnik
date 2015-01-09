var currentId;
var imageUploadUrl;

var editPanel;
var saveButton;
var cancelButton;

$( document ).ready(function() {
	editPanel = $('#editor');
	editPanel.css('display','none');
	
	// add click handlers to buttons
	saveButton = $('#save-md');
	cancelButton = $('#cancel-md');
	
	$('#imageEditor').css('display', 'none');
});

function edit(id) {
	currentId = id;
	// add editor to respective div
	var editId = '#edit' + currentId;
	editPanel.appendTo($(editId));
	getEditData();
	
	// prepare for image preview
	$('#imageEditor :input').val('');
   	editPanel.slideDown(400);
}

// put correct values in all fields
function getEditData() {
	var url = $.appBaseUrl + 'members/movies/' + currentId;
	$.ajax({
		url: url
		}).success(function(data) {
			$('#preview').empty();
			displayImages(data);
			
			$('#title').val(data['movie.title']);
			$('#rating').val(data['movie.rating']);
			$('#duration').val(data['movie.durationMinutes']);
			$('#genre').val(data['movie.genre']);
			$('#country').val(data['movie.country']);
			$('#year').val(data['movie.year']);
			$('#director').val(data['movie.director']);
			$('#cast').val(data['movie.cast']);
			$('#description').val(data['movie.descriptionLong']);
	});
}

function reloadImages() {
	var url = $.appBaseUrl + 'members/movies/' + currentId;
	$.ajax({
		url: url
		}).success(function(data) {
			displayImages(data);
	});
}

function displayImages(data) {
	$('#images').empty();
	// append radio buttons + images
	$.each(data['images'], function(index, value) {
		var button = $('<input>').attr({ 
            'type': 'radio',
            'name': 'logo', 
            'value': value['image.linkUrl']
        });
		// check logo
		if(value['image.isLogo'] == 1) {
			button.attr('checked', 'checked');
		}
		
		var img = $('<img />').attr({ 
            'src': value['image.linkUrl'],
            'width': '100px'
        });
		var li = $('<li>').append(button, img)
		$('#images').append(li);
	});
	// .. and link to add more
	var addBtn = $('<button />', {
		text: 'Neues Bild hinzufügen',
		onclick: 'addImage()',
		'class': 'small info' 
	});
	var delBtn = $('<button />', {
		text: 'Bilder löschen',
		onclick: 'openDeleteImages()',
		'class': 'small info' 
	});
	var liAdd = $('<li>').append(addBtn, delBtn );
	$('#images').append(liAdd);
}

function addImage() {
	var editId = '#edit' + currentId;
	imageUploadUrl = $.appBaseUrl + 'members/movies/' + currentId + '/images/upload';
	$('#fileupload').attr('action', imageUploadUrl);
	$('#save-img').css('display', 'none');
	$('#imageEditor').prependTo($(editId));
	$('#imageEditor').slideDown(400);
}

function preview() {
//  	TODO: check with regex if it is a valid url
	if($('#image_url').val().length > 0) {
		$('#preview').empty();
		var src = $('#image_url').val();
  		var previewImg = $('<img />').attr({
            'src': src,
            'width': '200px'
        });
  		$('#preview').append(previewImg);
  		$('#save-img').css('display', 'inline');
	} else {
		alert("Bitte URL eingeben!");
	}
}

function closeEditor() {
	$('#imageEditor').slideUp(400);
	$('#image_url').val('');
	// reset upload form
	$('#fileupload').html($('#fileupload').html());
	$('#preview').empty();
	$('#save-img').css('display', 'none');
}

function saveImage() {
	data = {};
    data['url'] = $('#image_url').val();
    
    $.ajax({
		url: $.appBaseUrl + 'members/movies/' + currentId + '/images',
		type: 'POST',
		data: JSON.stringify(data),
		dataType: 'json'
		}).success(function(data) {
			alert('Bild erfolgreich gespeichert');
			$('#imageEditor').hide();
			$('#preview').empty();
			$('#save-img').css('display', 'none');
			reloadImages();
	});
}

function validateInputFields(data) {
	if(data['movie.title'] == '' || data['movie.title'] == null ||
			data['movie.durationMinutes'] == '' || data['movie.durationMinutes'] == null ||
			data['movie.director'] == '' || data['movie.director'] == null) {
		alert('Die Felder mit Titel, Dauer und Regisseur dürfen nicht leer sein.');
		return false;
	} else {
		return true;
	}
}

function save() {
	data = {};
	data['image.linkUrl'] = $('input[name=logo]:checked').val();
    data['movie.title'] = $('#title').val();
    data['movie.rating'] = $('#rating').val();
    data['movie.durationMinutes'] = $('#duration').val();
    data['movie.genre'] = $('#genre').val();
    data['movie.country'] = $('#country').val();
    data['movie.year'] = $('#year').val();
    data['movie.director'] = $('#director').val();
    data['movie.cast'] = $('#cast').val();
    data['movie.descriptionLong'] = $('#description').val();
    
	if(validateInputFields(data)) {
		$.ajax({
			url: $.appBaseUrl + 'members/movies/' + currentId,
			type: 'POST',
			data: JSON.stringify(data),
			dataType: 'json'
			}).success(function(data) {
				alert('Eintrag erfolgreich gespeichert');
				console.log('function save, success callback');
				//editPanel.css('display', 'none');
				editPanel.slideUp(600);
				// unlink div, remove data and click handlers
				editPanel.remove();
				// reload page
				location.reload();
		});
	}
}

function cancel() {
	editPanel.slideUp(600);
}


// loads all urls from the current #images list and adds them to the modal dialog
function showDeleteImages() {
	var deleteList = $('#deleteImageList').empty();
	$.each($('#images img'), function(index, value) {
		var url = value.getAttribute('src');
		if (url.substring(0,4) === 'http' || url.substring(0,1) === '/') {
			var check = $('<input>').attr({ 
	            'type': 'checkbox',
	            'name': 'logo', 
	            'value': url,
	            'id': 'image_movie_check_' + index
	        });
			var img = $('<img />').attr({ 
	            'src': url,
	            'width': '100px',
	            'class': 'glyph-list'
	        });
	        var label = $('<label/>').attr({
	        	'for': 'image_movie_check_' + index
	        });
			deleteList.append( $('<li style="padding:20px;"/>').append(check, label.append(img)) );
		}
	});
}

// checks all images in the modal, deletes the selected ones
function deleteSelectedImages() {
	if ( confirm('Bilder wirklich löschen?') ) {
		var promises = [];
		$.each($('#deleteImageList li'), function(index, value) {
			var check = this.getElementsByTagName('input')[0];
			if ( check.checked ) {
				promises.push( deleteImageByUrl(check.getAttribute('value')) );
			} 
		});

		$.when.apply(undefined, promises).then(function() {
			// reload image list - wait for ajax completion
			console.log('delete done - reload images');
			reloadImages();
			$('#deleteImagesModal').foundation('reveal', 'close');
		}, function(jqXHDR) {
			// failure
			reloadImages();
			alert('Leider konnten nicht alle Bilder gelöscht werden.\n' +
				'HTTP ' + jqXHDR.status + ', Text: ' + jqXHDR.response );
		});
	}
}

function deleteImageByUrl(url) {
	var data = {};
    data['url'] = url;
    
    return $.ajax({
		url: $.appBaseUrl + 'members/movies/' + currentId + '/images',
		type: 'DELETE',
		data: JSON.stringify(data),
		dataType: 'json'
		}).success(function(data) {
			console.log('Bild gelöscht: ' + url);
		});
}

function cancelDeleteImages() {
	$('#deleteImagesModal').foundation('reveal', 'close');
}

function openDeleteImages() {
	showDeleteImages();
	$('#deleteImagesModal').foundation('reveal', 'open');
}
