let currentId;
let imageUploadUrl;

let editPanel;
let saveButton;
let cancelButton;

let converter;
let editor;

$( document ).ready(function() {
	editPanel = $('#editor');
	editPanel.css('display', 'none');

	saveButton = $('#save-md');
	cancelButton = $('#cancel-md');

	$('#imageEditor').css('display', 'none');

	converter = new Markdown.Converter();
	editor = new Markdown.Editor(converter);
	editor.run();
	hideImageButtons();
});

function hideImageButtons() {
	$('#wmd-image-button').css('display', 'none');
	$('#wmd-imageDB-button').css('display', 'none');
}

function edit(id) {
	currentId = id;
	// add editor to respective div
	const editId = '#edit' + currentId;
	editPanel.appendTo($(editId));
	getEditData();

	// prepare for image preview
	$('#imageEditor :input').val('');
   	editPanel.slideDown(400);
}

// put correct values in all fields
function getEditData() {
	$.ajax({
		url: $.appBaseUrl + 'members/movies/' + currentId
		}).done(function(data) {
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
		}).done(function(data) {
			displayImages(data);
	});
}

function displayImages(data) {
	const images = $('#images');
	images.empty();
	deleteImgSpecial('dropArtwork');
	deleteImgSpecial('dropFeatured');
    deleteImgSpecial('dropMovieVersionImage');

	// append images and new special images
    if (data['images'] != null) {
        $.each(data['images'], function(index, value) {
            // check logo and featured
            if (value['is_artwork'] == 1) {
                const imgA = $('<img />').attr({'src': value['link_url'], 'id': 'imgArtwork'});
                $('#dropArtwork img').replaceWith(imgA);
            }
            if (value['is_featured'] == 1) {
				const imgF = $('<img />').attr({'src': value['link_url'], 'id': 'imgFeatured'});
                $('#dropFeatured img').replaceWith(imgF);
            }
            if (value['is_version_image'] == 1) {
				const imgL = $('<img />').attr({'src': value['link_url'], 'id': 'imgMovieVersion'});
                $('#dropMovieVersionImage img').replaceWith(imgL);
            }

            var img = $('<img />').attr({
                'src': value['link_url'],
                'class': 'thumbnail',
                'draggable': true,
                'ondragstart': 'dragImg(event)'
            });
            images.append($('<div class="columns small-2 medium-4 text-center"></div>').append(img));
        });
    }

	// .. and link to add more
	const addBtn = $('<button />', {
		text: 'Neues Bild hinzufügen',
		onclick: 'addImage()',
		class: 'button small info'
	});
    const delBtn = $('<button />', {
        text: 'Bilder löschen',
        onclick: 'openDeleteImages()',
        class: 'button small info'
    });
	const liAdd = $('<div class="columns small-2 medium-4 text-center align-self-middle"></div>').append('<br>', addBtn, delBtn );
    images.append(liAdd);
	equilizeSpecialImages();
}

function addImage() {
	const editId = '#edit' + currentId;
	imageUploadUrl = $.appBaseUrl + 'members/movies/' + currentId + '/images/upload';
	$('#fileupload').attr('action', imageUploadUrl);
	$('#save-img').css('display', 'none');
	$('#imageEditor').prependTo($(editId)).slideDown(400);
}

function preview() {
	// TODO: check with regex if it is a valid url
	const imageUrl = $('#image_url').val();
	if (imageUrl.length > 0) {
		const preview = $('#preview');
		preview.empty();
		const previewImg = $('<img />').attr({
            'src': imageUrl,
            'width': '200px'
        });
  		preview.append(previewImg);
  		$('#save-img').css('display', 'inline');
	}
	else {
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
	const data = {
		url: $('#image_url').val()
	};

    $.ajax({
		url: $.appBaseUrl + 'members/movies/' + currentId + '/images',
		type: 'POST',
		data: JSON.stringify(data),
		dataType: 'json'
		}).done(function(data) {
			alert('Bild erfolgreich gespeichert');
			$('#imageEditor').hide();
			$('#preview').empty();
			$('#save-img').css('display', 'none');
			reloadImages();
	});
}

function validateInputFields(data) {
	if (data['movie.title'] === '' || data['movie.title'] == null ||
			data['movie.duration'] === '' || data['movie.duration'] == null ) {
		alert('Die Felder mit Titel und Dauer dürfen nicht leer sein.');
		return false;
	}
	else {
		return true;
	}
}

function save() {
	const data = {};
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

	if (validateInputFields(data)) {
		$.ajax({
			url: $.appBaseUrl + 'members/movies/' + currentId,
			type: 'POST',
			data: JSON.stringify(data),
			dataType: 'json'
			}).done(function(data) {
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
	const inp = $('#movie_featured');
	const wasFeatured = inp.val();

	$.ajax({
		url: $.appBaseUrl + 'members/movies/' + currentId + '/featured/' + (wasFeatured == 1 ? 0 : 1),
		type: 'PUT',
		dataType: 'json'
		}).done(function(data) {
			if ( wasFeatured == 1) {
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
	const deleteList = $('#deleteImageList').empty();
	$.each($('#images img'), function(index, value) {
		const url = value.getAttribute('src');
		if (url.substring(0, 4) === 'http' || url.substring(0, 1) === '/') {
			const check = $('<input>').attr({
	            'type': 'checkbox',
	            'name': 'logo',
	            'value': url,
	            'id': 'image_movie_check_' + index
	        });
			const img = $('<img />').attr({
	            'src': url,
	            'width': '100px',
	            'class': 'glyph-list'
	        });
			const label = $('<label/>').attr({
	        	'for': 'image_movie_check_' + index
	        });
			deleteList.append( $('<li style="padding:10px;"/>').append(check, label.append(img)) );
		}
	});
}

// checks all images in the modal, deletes the selected ones
function deleteSelectedImages() {
	if (confirm('Bilder wirklich löschen?')) {
		const promises = [];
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
			$('#deleteImagesModal').foundation('close');
		}, function(jqXHDR) {
			// failure
			reloadImages();
			alert('Leider konnten nicht alle Bilder gelöscht werden.\n' +
				'HTTP ' + jqXHDR.status + ', Text: ' + jqXHDR.response );
		});
	}
}

function deleteImageByUrl(url) {
	const data = {
		url: url
	};

    return $.ajax({
		url: $.appBaseUrl + 'members/movies/' + currentId + '/images',
		type: 'DELETE',
		data: JSON.stringify(data),
		dataType: 'json'
		}).done(function(data) {
			console.log('Bild gelöscht: ' + url);
		});
}

function cancelDeleteImages() {
	$('#deleteImagesModal').foundation('close');
}

function openDeleteImages() {
	showDeleteImages();
	$('#deleteImagesModal').foundation('open');
}

//
// drag-n-drop handling for artwork and featured images
// ====================================================
//
function allowDrop(ev) {
    ev.preventDefault();
}

function dragImg(ev) {
	// ev.target.src converts relative paths to absolute with host - must use jquery instead to get
	// real relative one if set
	// implicit set DataTransferItems use absolute src too, must set own one
    ev.dataTransfer.setData('text/uri-list', $(ev.target).attr('src'));
}

function dropImgSpecial(dropId, imageId, ev) {
    const url = ev.dataTransfer.getData('text/uri-list');
    const img = $('<img />').attr({'src': url, 'id': imageId});
	ev.preventDefault();
    $('#' + dropId + ' img').replaceWith(img);
	equilizeSpecialImages();
}

function deleteImgSpecial(dropId) {
  const img = $('<img />').attr({'src': '', 'id': 'imgArtwork'});
  $('#' + dropId + ' img').replaceWith(img);
  equilizeSpecialImages();
}

function equilizeSpecialImages() {
	setTimeout(function() {
		$('#specialImageRow').foundation('getHeights', function(heights) {
			console.log(heights);
		});
	}, 1000);
}
