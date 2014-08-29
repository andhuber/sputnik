	var converter;
	var editor;
	var editPanel;
	var saveButton; 
	var cancelButton;
	var switchButton;
	var previewButton; 
	
	$( document ).ready(function() {
		converter = new Markdown.Converter();
		editor = new Markdown.Editor(converter);
		editor.run();
		editPanel = $("#editor");
		editPanel.css('display','none');
		$("#html-wrapper").css('display','none');
		
		saveButton = editPanel.find('#save-md');
		cancelButton = editPanel.find('#cancel-md');
		switchButton = editPanel.find('#switch-md');
		previewButton = $('<button>').attr({class: 'btn', id:'preview-md'});
		previewButton.text("Textvorschau");
	});
	
	function create() {
		console.log("function create, opening editor panel");
		var editWrapper = $("#addPage");
		// add editor to respective div 
    	editPanel.appendTo(editWrapper);
    	
    	// add click handlers to buttons
    	saveButton.click(function() {
    		save(0, 1);
    	});
    	cancelButton.click(function() {
    		cancel();
    	});
    	switchButton.click(function() {
    		changeToHTML(0);
    	});
    	
    	// empty input fields
    	$('#page-title').val('');
    	$('#page-url').val('');
    	$('#wmd-input').val('');
    	editor.refreshPreview();
    	
    	editPanel.slideDown(600);
	}
	
	function edit(id, title, url) {
    	console.log("function edit, id: " + id + ", opening editor panel");
    	
    	var editId = "#edit" + id;
    	var editWrapper = $(editId);
    	
    	// add editor to respective div 
    	editPanel.appendTo(editWrapper);
    	
    	// add click handlers to buttons
    	saveButton.click(function() {
    		save(id, 1);
    	});
    	cancelButton.click(function() {
    		cancel();
    	});
    	switchButton.click(function() {
    		changeToHTML(id);
    	});
    	
    	// add title and text to editor
    	$('#page-title').val(title);
    	$('#page-url').val(url);
    	
    	getEditData(id);
    	
    	editPanel.slideDown(600);
    }
	
	function getEditData(id) {
    	var url = "/pages/edit/" + id;
    	$.ajax({
			url: url
			}).success(function(data) {
				// use html editor
				if(data["body_markdown"] == null || data["body_markdown"] == "") {
					$('#wmd-input').val('');
					$('#html-wrapper').css('display', 'block');
					$('#html-preview').empty();
					$('#markdown-wrapper').css('display', 'none');
				} 
				// use markdown editor
				else {
					$('#wmd-input').val(data["body_markdown"]);
					$('#html-wrapper').css('display', 'none');
					$('#markdown-wrapper').css('display', 'block');
				}
				
			  	$('#html-input').val(data["body"]);
			  	editor.refreshPreview();
			  	console.log("function getEditData, success callback");
		}).error(function(data) {
			console.log("function getEditData, error callback");
		});
    }
	
	function cancel() {
		editPanel.slideUp(600);
	}
	
	function getInputValues(markdown) {
		var item = {};
        item ["title"] = $("#page-title").val();
        item ["url"] = $("#page-url").val().toLowerCase();
        
     // different values for html vs. markdown (default) input
        if(markdown == 0) {
        	item ["body"] = $("#html-input").val();
            item ["body_markdown"] = "";
        } else {
        	item ["body"] = converter.makeHtml($("#wmd-input").val());
            item ["body_markdown"] = $("#wmd-input").val();
        }
        return item;
	}
	
	// param markdown: 1 - from markdown editor, 0 - from html editor
	function save(id, markdown) {
        var item = getInputValues(markdown);
        var URL = (id == 0) ? "/pages/create" : "/pages/edit/" + id;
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

	function changeToHTML(id) {
		$("#markdown-wrapper").css('display','none');
		
		// preview button
		previewButton.click(function() {
			showPreview();
		});
		$("#button-panel").append(previewButton);
		// previewButton.css('float', 'right');
		// $("#html-wrapper").prepend(previewButton);
		
		// switch button needs different label and click handler, remove old click handler first
		switchButton.text('Zum Markdown-Editor');
		switchButton.unbind('click');
		switchButton.click(function() {
			changeToMarkdown(id);
		});
		
		// save button needs different click handler
		saveButton.unbind('click');
		if(id != 0) {
			saveButton.click(function() {
				save(id, 0);
			});
		} else {
			saveButton.click(function() {
				save(0, 0);
			});
		}	
		
		// convert text to html and show in input textarea, empty preview 
		var html = converter.makeHtml($("#wmd-input").val());
		$('#html-input').val(html);
		$('#html-preview').empty();
		
		$("#html-wrapper").slideDown(600);
	}
	
	function changeToMarkdown(id) {
		// user needs to confirm he knows what he is doing
		var check = confirm("Wollen Sie wirklich zurück zum Markdown-Editor wechseln? Es könnte Verluste geben.");
		if (check == false) {
			history.back();
		}
		else {
			// undo all changes made in changeToHTML()
			previewButton.remove();
			switchButton.text('Zum HTML-Editor');
			switchButton.unbind('click');
			switchButton.click(function() {
				changeToHTML(id);
			});
			saveButton.unbind('click');
			// id is 0 if you are creating a page, some int if you are editing one
			if(id != 0) {
				saveButton.click(function() {
					save(id, 1);
				});
			} else {
				saveButton.click(function() {
					save(0, 1);
				});
			}	
			
			// convert text to markdown and show in input textarea 
			var markdown = toMarkdown($('#html-input').val());
			$('#wmd-input').val(markdown);
			
			$("#html-wrapper").css('display','none');
			$("#markdown-wrapper").slideDown(600);
		} 
	}
	
	function showPreview() {
		$('#html-preview').empty();
		var htmlString = $('#html-input').val();
		var html = $.parseHTML(htmlString);
		$('#html-preview').append(html);
	}