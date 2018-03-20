var currentId;
var imageUploadUrl;

var editPanel;
var saveButton;
var cancelButton;

var converter;
var editor;

$( document ).ready(function() {
	editPanel = $('#editor');
	editPanel.css('display','none');

	saveButton = $('#save-md');
	cancelButton = $('#cancel-md');

	$('#imageEditor').css('display', 'none');

	converter = new Markdown.Converter();
	editor = new Markdown.Editor(converter);
	editor.run();
	hideImageButtons();
});

function hideImageButtons() {
	$('#wmd-image-button').css('display','none');
	$('#wmd-imageDB-button').css('display','none');
}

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

			// special until all fields are editable
			if (data['title_version'] != null && data['title_version'].length > 0) {
				$('#title').val(data['title_version']);
			}
			else {
				$('#title').val(data['title']);
			}
			if (data['desc_version'] != null && data['desc_version'].length > 0) {
				$('#wmd-input').val(data['desc_version']);
			}
			else {
				$('#wmd-input').val(data['desc']);
			}
			$('#rating').val(data['rating']);
			$('#duration').val(data['duration']);
			$('#genre').val(data['genre']);
			$('#country').val(data['country']);
			$('#year').val(data['year']);
			$('#director').val(data['director']);
			$('#cast').val(data['cast']);
			$('#website').val(data['website']);
			$('#trailer').val(data['trailer']);
			$('#movie_language').val(data['language']);
			$('#movie_version').val(data['version']);
			$('#movie_featured').val(data['is_featured']);
			// toggle button to add/remove from startpage
			if (data['is_featured'] == 1) {
				// set
				$('#setFeatured').removeClass('info').addClass('warning')
						.text('Von Startseite entfernen');
			}
			else {
				// unset
				$('#setFeatured').removeClass('warning').addClass('info')
						.text('Zur Startseite hinzufügen');
			}
			prepareEditor(data);
	});
}

function prepareEditor(data) {
	// show given content in input textarea
	var wmdInput = $('#wmd-input');
    wmdInput.val(toMarkdown(wmdInput.val()));
	$('#markdown-wrapper').css('display', 'block');
  	editor.refreshPreview();
}

function reloadImages() {
	var url = $.appBaseUrl + 'members/movies/' + currentId + '/images';
	$.ajax({
		url: url
		}).success(function(data) {
			displayImages(data);
	});
}

function displayImages(data) {
	var images = $('#images');
	images.empty();
	deleteImgSpecial('dropArtwork');
	deleteImgSpecial('dropFeatured');
    deleteImgSpecial('dropMovieVersionImage');

	// append images and new special images
    if (data['images'] != null) {
        $.each(data['images'], function(index, value) {
            // check logo and featured
            if (value['is_artwork'] == 1) {
                var imgA = $('<img />').attr({'src': value['link_url'], 'id': 'imgArtwork', width: '100px'});
                $('#dropArtwork img').replaceWith(imgA);
            }
            if (value['is_featured'] == 1) {
                var imgF = $('<img />').attr({'src': value['link_url'], 'id': 'imgFeatured', width: '100px'});
                $('#dropFeatured img').replaceWith(imgF);
            }
            if (value['is_version_image'] == 1) {
                var imgL = $('<img />').attr({'src': value['link_url'], 'id': 'imgMovieVersion', width: '100px'});
                $('#dropMovieVersionImage img').replaceWith(imgL);
            }

            var img = $('<img />').attr({
                'src': value['link_url'],
                'width': '100px',
                'draggable': true,
                'ondragstart': 'dragImg(event)'
            });
            images.append($('<li>').append(img));
        });
    }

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
    images.append(liAdd);
}

function addImage() {
	var editId = '#edit' + currentId;
	imageUploadUrl = $.appBaseUrl + 'members/movies/' + currentId + '/images/upload';
	$('#fileupload').attr('action', imageUploadUrl);
	$('#save-img').css('display', 'none');
	$('#imageEditor').prependTo($(editId)).slideDown(400);
}

function preview() {
	// TODO: check with regex if it is a valid url
	var imageUrl = $('#image_url').val();
	if(imageUrl.length > 0) {
		var preview = $('#preview');
		preview.empty();
  		var previewImg = $('<img />').attr({
            'src': imageUrl,
            'width': '200px'
        });
  		preview.append(previewImg);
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

// saves external image with provided URL
function saveImage() {
	var data = {};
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
	if(data['movie.title'] === '' || data['movie.title'] == null ||
			data['movie.duration'] === '' || data['movie.duration'] == null ) {
		alert('Die Felder mit Titel und Dauer dürfen nicht leer sein.');
		return false;
	} else {
		return true;
	}
}

function save() {
	var data = {};
	data['image.artwork'] = $('#imgArtwork').attr('src');
	data['image.featured'] = $('#imgFeatured').attr('src');
    data['image.version'] = $('#imgMovieVersion').attr('src');
    data['movie.title'] = $('#title').val();
    data['movie.rating'] = $('#rating').val();
    data['movie.duration'] = $('#duration').val();
    data['movie.genre'] = $('#genre').val();
    data['movie.country'] = $('#country').val();
    data['movie.year'] = $('#year').val();
    data['movie.director'] = $('#director').val();
    data['movie.cast'] = $('#cast').val();
    data['movie.desc'] = converter.makeHtml($('#wmd-input').val());
    data['movie.featured'] = $('#movie_featured').val();
    data['movie.version'] = $('#movie_version').val();
    data['movie.language'] = $('#movie_language').val();
    data['movie.trailer'] = $('#trailer').val();
    data['movie.website'] = $('#website').val();

	if(validateInputFields(data)) {
		$.ajax({
			url: $.appBaseUrl + 'members/movies/' + currentId,
			type: 'POST',
			data: JSON.stringify(data),
			dataType: 'json'
			}).success(function(data) {
				alert('Eintrag erfolgreich gespeichert');
				console.log('function save, success callback');
				editPanel.slideUp(600);
				editPanel.remove();
				// reload page
				location.reload();
		});
	}
}

function cancel() {
	editPanel.slideUp(600);
}

function setAsFeatured() {
	var inp = $('#movie_featured');
	var was_featured = inp.val();

	$.ajax({
		url: $.appBaseUrl + 'members/movies/' + currentId + '/featured/' + (was_featured==1 ? 0 : 1),
		type: 'PUT',
		dataType: 'json'
		}).success(function(data) {
			if ( was_featured == 1) {
				// unset
				$('#setFeatured').removeClass('warning').addClass('info')
						.text('Zur Startseite hinzufügen');
				inp.val(0);
				$('#ad' + currentId).children('.movie_feature').remove();
			}
			else {
				// set
				$('#setFeatured').removeClass('info').addClass('warning')
						.text('Von Startseite entfernen');
				inp.val(1);
				var txt = $('<span/>').attr({'class': 'movie_feature label round info'})
						.text(' --- Startseite ---');
				$('#ad' + currentId + ' a:first-child').after(txt);
			}
		});
}

//
// Handling for delete images modal dialog
// =======================================
//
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
			deleteList.append( $('<li style="padding:10px;"/>').append(check, label.append(img)) );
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

//
// drag-n-drop handling for artwork and featured images
// ====================================================
//
function allowDrop(ev) {
    ev.preventDefault();
}

function dragImg(ev) {
	// ev.srcElement.src converts relative paths to absolute with host - must use jquery instead to get
	// real relative one if set
	// implicit set DataTransferItems use absolute src too, must set own one
    ev.dataTransfer.setData("imgUrl", $(ev.srcElement).attr('src'));
}

function dropImgSpecial(dropId, imageId, ev) {
    ev.preventDefault();
    var url = ev.dataTransfer.getData("imgUrl");
    var img = $('<img />').attr({'src': url, 'id': imageId, width: '100px'});
    $('#' + dropId + ' img').replaceWith(img);
}

function deleteImgSpecial(dropId) {
  var img = $('<img />').attr({'src': '', 'id': 'imgArtwork', width: '100px', heigth: '50px'});
  $('#' + dropId + ' img').replaceWith(img);
}

