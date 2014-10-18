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

  	
  	function addImage() {
  		var editId = '#edit' + currentId;
  		imageUploadUrl = "/members/movies/images/upload/" + currentId;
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
  	
  	function saveImage() {
  		data = {};
        data['url'] = $('#image_url').val();
        
        $.ajax({
			url: '/members/movies/images/' + currentId,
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
