	$( document ).ready(function() {
		$('#delete-md').css('display', 'none');
		loadImages();
	});
  
  	function loadImages() {
  		$.ajax({
			url: $.appBaseUrl + 'members/cms/images'
			}).success(function(data) {
				$('#delete-md').css('display', 'none');
				$('#imageDisplay').empty();
				
				if(data.length > 0) {
//					show delete button
					$('#delete-md').css('display', 'block');
//					iterate over id array
					$.each(data, function(key, value) {
						var label = $('<label>').attr({
							'for': value
						});
						var src = '/thumb/' + value;
			  	  		var img = $('<img />').attr({ 
			  	            'src': src
			  	        });
			  	  		var checkbox = $('<input>').attr({ 
			  	  			'id': value,
			  	            'type': 'checkbox',
			  	            'name': value
			  	        });
			  	  		label.prepend(img);
			  	  		$('#imageDisplay').prepend( $('<li style="padding:10px;"/>').prepend(checkbox, $('<br/>'), label));
					});
				}
		});
  	}

  	function deleteSelected() {
  		$('#imageDisplay').find('input:checked').each(function(index, value) {
  			// check if image is used in a page
			$.ajax({
				url: $.appBaseUrl + 'members/cms/images/' + this.name,
				method: 'delete'
				}).success(function(data) {
					loadImages();
				}).error(function(data) {
					alert(data.responseText);
					loadImages();
				});
  		});
  	}