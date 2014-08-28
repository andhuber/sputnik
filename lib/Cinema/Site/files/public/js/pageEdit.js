
	function move(id, mode) {
		item = {};
		// 0 - up, -1 - down, else mode is position to be taken
		if(mode == 0) {
			item ['mode'] = 'up';
		} else if (mode == -1){
			item ['mode'] = 'down';
		} else {
			item ['mode'] = mode;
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
	
	
