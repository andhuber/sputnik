
	function moveUp(id) {
		alert("up " + id);
	}
	
	function moveDown(id) {
		item = {};
		item ['mode'] = 'down';
		
		$.ajax({
			url: "/pages/move/" + id,
			type: 'POST',
			data: JSON.stringify(item),
			dataType: 'json'
			}).success(function(data) {
				location.reload();
		}).error(function(data) {
			
		});
	}
	
	
