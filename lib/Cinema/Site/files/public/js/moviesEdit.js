	var currentId;
	
	var editPanel;
	var saveButton; 
	var cancelButton;
	
	$( document ).ready(function() {
		editPanel = $('#editor');
		editPanel.css('display','none');
		
		// add click handlers to buttons
    	saveButton = $('#save-md');
    	saveButton.click(function() {
    		save();
    	});
    	
    	cancelButton = $('#cancel-md');
    	cancelButton.click(function() {
    		cancel();
    	});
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
    	$('#save-img').click(function() {
  			preview(id);
  		});
    	
    	//editPanel.css('display', 'block');
    	editPanel.slideDown(600);
    }
  
    // put correct values in all fields
  	function getEditData() {
    	var url = '/members/movies/' + currentId;
    	$.ajax({
			url: url
			}).success(function(data) {
//				clear divs
				$('#images').empty();
				$('#preview').empty();
				$('#save-img').html('Bildvorschau');
				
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
				
				/*var add = $('<button/>', {
				        text: 'Neues Bild hinzufügen',
				        click: function () {
				        	addImage(data['movie.id']); 
				        }
				});*/
				var add = $('<a />', {
					text: 'Neues Bild hinzufügen',
					href: '#',
			        click: function() {
			        	addImage(data['movie.id']); 
			        }
				});
				$('#images').append(add);
				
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
  	
  	function addImage(id) {
  		var editId = '#edit' + currentId;
  		$('#imageEditor').prependTo($(editId));
  		$('#save-img').click(function() {
  			preview(id);
  		});
  		$('#imageEditor').slideDown(600);
  	}
  	
  	function preview(id) {
//  	TODO: check with regex if it is a valid url
  		if($('#imageEditor :input').val().length > 0) {
  			$('#preview').empty();
  			var src = $('#imageEditor :input').val();
  	  		var previewImg = $('<img />').attr({ 
  	            'src': src,
  	            'width': '200px'
  	        });
  	  		$('#preview').append(previewImg);
  	  		$('#save-img').html('Speichern');
  	  		$('#save-img').click(function() {
  	  			saveImage(id);
  	  		});
  		} else {
  			alert("Bitte URL eingeben!");
  		}
  	}
  	
  	function closeEditor() {
  		$('#imageEditor').slideUp(600);
  		$('#imageEditor :input').val('');
  		$('#preview').empty();
  		$('#save-img').html('Bildvorschau');
//  	TODO: check if click handler is removed as planned
  		$('#save-img').off('click');
  	}
  	
  	function saveImage(id) {
  		data = {};
        data['url'] = $('#imageEditor :input').val();
        
        $.ajax({
			url: '/members/images/' + id,
			type: 'POST',
			data: JSON.stringify(data),
			dataType: 'json'
			}).success(function(data) {
				alert('Bild erfolgreich gespeichert');
				$('#imageEditor').slideUp(600);
				$('#preview').empty();
				$('#save-img').html('Bildvorschau');
				location.reload();
		});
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
    
	function cancel() {
		editPanel.slideUp(600);
	}
