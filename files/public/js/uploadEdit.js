	$( document ).ready(function() {
		$('#delete-md').css('display', 'none');
		loadImages();
	});

  	function loadImages() {
  		$.ajax({
			url: $.appBaseUrl + 'members/cms/images'
			}).done(function(data) {
				$('#delete-md').css('display', 'none');
				$('#imageDisplay').empty();

				if(data.length > 0) {
					// show delete button
					$('#delete-md').css('display', 'block');
					// iterate over id array
					$.each(data, function(key, value) {
						const label = $('<label>').attr({
							'for': value
						});
			  	  		const img = $('<img />').attr({
			  	            'src': '/thumb/' + value
			  	        });
			  	  		const checkbox = $('<input>').attr({
			  	  			'id': value,
			  	            'type': 'checkbox',
			  	            'name': value
			  	        });
			  	  		label.prepend(img);
						const div = $('<div class="columns small-4 large-3"></div>')
							.prepend($('<div class="callout" data-equilizer-watch></div>')
								.prepend(checkbox, $('<br/>'), label));
			  	  		$('#imageDisplay').prepend(div);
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
				}).done(function() {
					loadImages();
				}).fail(function(data) {
					alert(data.responseText);
					loadImages();
				});
  		});
  	}
