
	function move(id, mode) {
		item = {};
		// 0 - up, -1 - down, else mode is position that item will be moved to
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
	
	// 1 - publish, 0 - unpublish
	function publish(id, publish) {
		console.log("function publish, id: " + id);
		if(publish == 1) {
			console.log("publish mode");
		} else {
			console.log("unpublish mode");
		}
		
		item = {};
		item ["publish"] = publish;
		
		$.ajax({
			url: "/pages/publish/" + id,
			type: 'POST',
			data: JSON.stringify(item),
			dataType: 'json'
			}).success(function(data) {
				if(publish == 1) {
					alert("Seite erfolgreich veröffentlicht");
					console.log("function publish, mode publish, success callback");
				} else {
					alert("Seite erfolgreich entöffentlicht");
					console.log("function publish, mode unpublish, success callback");
				}
				
				location.reload();
		}).error(function(data) {
			console.log("function publish, error callback");
		});
	}

	function deletePage(id) {
		console.log("function deletePage, id: " + id);
		$.ajax({
			url: "/pages/delete/" + id,
			type: 'DELETE'
			}).success(function(data) {
				alert("Seite erfolgreich gelöscht");
				location.reload();
		}).error(function(data) {
		});
	}