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
    	
//    	prepare for image preview
    	$('#imageEditor :input').val('');
    	
    	//editPanel.css('display', 'block');
    	editPanel.slideDown(400);
    }
  
    // put correct values in all fields
  	function getEditData() {
    	var url = '/members/movies/' + currentId;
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
  		var url = '/members/movies/' + currentId;
    	$.ajax({
			url: url
			}).success(function(data) {
				displayImages(data);
		});
  	}
  	
  	function displayImages(data) {
  	// clear divs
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
			
			$('#images').append(button, img);
		});
		
		var add = $('<a />', {
			text: 'Neues Bild hinzufügen',
			href: '#',
	        click: function() {
	        	addImage(); 
	        }
		});
		
//		var upload = $('<a />', {
//			text: 'Bild vom Rechner hochladen',
//			href: '#',
//	        click: function() {
//	        	uploadImage(); 
//	        }
//		});
		
		$('#images').prepend(add, $('<br />'));
  	}
  	
  	function uploadImage() {
  		$.ajax({
			url: '/members/images/upload/' + currentId
			}).success(function(data) {
				alert('Bild erfolgreich gespeichert');
//				$('#imageEditor').hide();
//				$('#preview').empty();
//				$('#save-img').css('display', 'none');
//				reloadImages();
		});
  	}
  	
  	function addImage() {
  		var editId = '#edit' + currentId;
  		imageUploadUrl = "/members/images/upload/" + currentId;
  		$('#uploadForm').attr('action', imageUploadUrl);
  		$('#save-img').css('display', 'none');
  		$('#imageEditor').prependTo($(editId));
  		$('#imageEditor').slideDown(400);
  	}
  	
  	function checkUpload() {
  		if($('#uploadImage').val() == '') {
  			alert('Bitte wählen Sie ein Bild aus.');
  			return false;
  		} 
//  		$('#imageEditor').hide();
//		$('#preview').empty();
//		$('#save-img').css('display', 'none');
//		reloadImages();
  		return true;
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
  		$('#imageEditor :input').val('');
  		$('#preview').empty();
  		$('#save-img').css('display', 'none');
  	}
  	
  	function saveImage() {
  		data = {};
        data['url'] = $('#image_url').val();
        
        $.ajax({
			url: '/members/images/' + currentId,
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
				url: '/members/movies/' + currentId,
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
