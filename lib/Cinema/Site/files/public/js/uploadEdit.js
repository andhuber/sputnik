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
						var src = '/thumb/' + value;
			  	  		var img = $('<img />').attr({ 
			  	            'src': src
			  	        });
			  	  		var checkbox = $('<input>').attr({ 
			  	            'type': 'checkbox',
			  	            'name': value
			  	        });
			  	  		$('#imageDisplay').prepend(img, checkbox);
					});
				}
		});
  	}

  	function deleteSelected() {
  		$('#imageDisplay').find('input').each(function(index, value) {
  			if(this.checked) {
//  			check if image is used in a page
  				$.ajax({
  					url: $.appBaseUrl + 'members/cms/images/' + this.name,
  					method: 'delete'
  					}).success(function(data) {
  						loadImages();
  					}).error(function(data) {
  						alert(data.responseText);
  						loadImages();
  					});
  			}
  		});
  	}