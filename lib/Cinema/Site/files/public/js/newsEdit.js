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
    	
    	$("#editor").css('display', 'block');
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
		
		$.ajax({
			url: "/news/edit/" + id,
			type: 'POST',
			data: JSON.stringify(item),
			dataType: 'json'
			}).success(function(data) {
				alert("Datensatz erfolgreich gespeichert");
		});
		
		editPanel.css('display', 'none');
		// unlink div, remove data and click handlers
		editPanel.remove();
		location.reload();
	}
	
	function cancel() {
		editPanel.css('display', 'none');
		editPanel.find('textarea').val("");
	}
	
	// doOpen: 1 - open editor, 0 - close editor
	function toggleEditor(doOpen) {
		var hidden = editPanel.is(":hidden");
		// open on edit
		if((doOpen == 1 && hidden == true) || (doOpen == 0 && hidden == false)) {
			editPanel.slideToggle(800);
		}
    } 