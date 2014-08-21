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
	
	function create() {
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
    	var url = "/news/edit/" + id;
    	$.ajax({
			url: url
			}).success(function(data) {
				var body = (data["body_markdown"] == null || data["body_markdown"] == "") ? data["body"] : data["body_markdown"];
			  	element.val(body);
			  	editor.refreshPreview();
		});
    }
    
    function save(id) {
		item = {};
        item ["title"] = $("#page-title").val();
        item ["body"] = converter.makeHtml($("#wmd-input").val());
        item ["body_markdown"] = $("#wmd-input").val();
        
        var URL = (id == 0) ? "/news/create" : "/news/edit/" + id;
		
		$.ajax({
			url: URL,
			type: 'POST',
			data: JSON.stringify(item),
			dataType: 'json'
			}).success(function(data) {
				alert("Eintrag erfolgreich gespeichert");
				//editPanel.css('display', 'none');
				editPanel.slideUp(600);
				// unlink div, remove data and click handlers
				editPanel.remove();
				// reload page
				location.reload();
		});
	}
    
	function cancel() {
		//editPanel.css('display', 'none');
		editPanel.slideUp(600);
	}

	function deleteEntry(id) {
		$.ajax({
			url: "/news/delete/" + id
			}).success(function(data) {
				alert("Eintrag erfolgreich gelöscht");
				location.reload();
		});
	}
	
	// 1 - publish, 0 - unpublish
	function publish(id, publish) {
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
				} else {
					alert("Eintrag erfolgreich entöffentlicht");
				}
				
				location.reload();
		});
	}
