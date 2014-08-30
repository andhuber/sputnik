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
	});

    function edit(id) {
    	currentId = id;
    	
    	// add editor to respective div 
    	var editId = '#edit' + currentId;
    	editPanel.appendTo($(editId));
    	
    	getEditData();
    	
    	//editPanel.css('display', 'block');
    	editPanel.slideDown(600);
    }
  
    // put correct values in all fields
  	function getEditData() {
    	var url = '/members/movies/' + currentId;
    	$.ajax({
			url: url
			}).success(function(data) {
				$('#title').val(data['movie.title']);
				$('#rating').val(data['movie.rating']);
				$('#duration').val(data['movie.durationMinutes']);
				$('#genre').val(data['movie.genre']);
				$('#country').val(data['movie.country']);
				$('#year').val(data['movie.year']);
				$('#director').val(data['movie.director']);
				$('#cast').val(data['movie.cast']);
				$('#logo').val(data['image.linkUrl']);
				$('#description').val(data['movie.descriptionLong']);
				
			  	editor.refreshPreview();
		});
    }
    
    function save() {
		data = {};
        data['movie.title'] = $('#title').val();
        data['movie.rating'] = $('#rating').val();
        data['movie.durationMinutes'] = $('#duration').val();
        data['movie.genre'] = $('#genre').val();
        data['movie.country'] = $('#country').val();
        data['movie.year'] = $('#year').val();
        data['movie.director'] = $('#director').val();
        data['movie.cast'] = $('#cast').val();
        data['image.linkUrl'] = $('#logo').val();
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
