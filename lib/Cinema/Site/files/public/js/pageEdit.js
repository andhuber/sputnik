	var converter;
	var editor;
	var editPanel;
	
	$( document ).ready(function() {
		converter = new Markdown.Converter();
		editor = new Markdown.Editor(converter);
		editor.run();
		editPanel = $("#editor");
		editPanel.css('display','none');
	});
	
	function moveUp(id) {
		alert("up " + id);
	}
	
	function moveDown(id) {
		alert("down " + id);
	}
	
	function create() {
		console.log("function create, opening editor panel");
		var editWrapper = $("#addNews");
		// add editor to respective div 
    	editPanel.appendTo(editWrapper);
    	
    	// add click handlers to buttons
    	var saveButton = editPanel.find('#save-md');
    	saveButton.click(function() {
    		save(0);
    	});
    	
    	var cancelButton = editPanel.find('#cancel-md');
    	cancelButton.click(function() {
    		cancel();
    	});
    	
    	// empty input fields
    	editPanel.find('input').val('');
    	editPanel.find('textarea').val('');
    	editor.refreshPreview();
    	
    	editPanel.slideDown(600);
	}

    function edit(id, title) {
    	console.log("function edit, id: " + id + ", opening editor panel");
    	
    	var editId = "#edit" + id;
    	var editWrapper = $(editId);
    	
    	// add editor to respective div 
    	editPanel.appendTo(editWrapper);
    	
    	// add click handlers to buttons
    	var saveButton = editPanel.find('#save-md');
    	saveButton.click(function() {
    		save(id);
    	});
    	
    	var cancelButton = editPanel.find('#cancel-md');
    	cancelButton.click(function() {
    		cancel();
    	});
    	
    	// add title and text to editor
    	editPanel.find('input').val(title);
    	getEditData(id, editPanel.find('textarea'));
    	
    	//editPanel.css('display', 'block');
    	editPanel.slideDown(600);
    }
  
  	function getEditData(id, element) {
  		console.log("function getEditData, id: " + id);
    	var url = "/news/edit/" + id;
    	$.ajax({
			url: url
			}).success(function(data) {
				var body = (data["body_markdown"] == null || data["body_markdown"] == "") ? data["body"] : data["body_markdown"];
			  	element.val(body);
			  	editor.refreshPreview();
			  	console.log("function getEditData, success callback");
		}).error(function(data) {
			console.log("function getEditData, error callback");
		});
    }
    
    function save(id) {
		item = {};
        item ["title"] = $("#page-title").val();
        item ["body"] = converter.makeHtml($("#wmd-input").val());
        item ["body_markdown"] = $("#wmd-input").val();
        
        var URL = (id == 0) ? "/news/create" : "/news/edit/" + id;
		
        console.log("function save, url: " + URL);
        
		$.ajax({
			url: URL,
			type: 'POST',
			data: JSON.stringify(item),
			dataType: 'json'
			}).success(function(data) {
				alert("Eintrag erfolgreich gespeichert");
				console.log("function save, success callback");
				//editPanel.css('display', 'none');
				editPanel.slideUp(600);
				// unlink div, remove data and click handlers
				editPanel.remove();
				// reload page
				location.reload();
		}).error(function(data) {
			console.log("function save, error callback");
		});
	}
    
	function cancel() {
		//editPanel.css('display', 'none');
		editPanel.slideUp(600);
		console.log("cancel button clicked");
	}

	function deleteEntry(id) {
		console.log("function deleteEntry, id: " + id);
		$.ajax({
			url: "/news/delete/" + id
			}).success(function(data) {
				console.log("function deleteEntry, success callback");
				alert("Eintrag erfolgreich gelöscht");
				location.reload();
		}).error(function(data) {
			console.log("function deleteEntry, error callback");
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
			url: "/news/publish/" + id,
			type: 'POST',
			data: JSON.stringify(item),
			dataType: 'json'
			}).success(function(data) {
				if(publish == 1) {
					alert("Eintrag erfolgreich veröffentlicht");
					console.log("function publish, mode publish, success callback");
				} else {
					alert("Eintrag erfolgreich entöffentlicht");
					console.log("function publish, mode unpublish, success callback");
				}
				
				location.reload();
		}).error(function(data) {
			console.log("function publish, error callback");
		});
	}
