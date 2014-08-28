
	function move(id, mode) {
		item = {};
		// 1 - up, 0 - down
		if(mode) {
			item ['mode'] = 'up';
		} else {
			item ['mode'] = 'down';
		}
		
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
	
	
