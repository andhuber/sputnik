	var converter;
	var editor;
	
	var currentId;
	
	var editPanel;
	var saveButton; 
	var cancelButton;
	
	$( document ).ready(function() {
		converter = new Markdown.Converter();
		editor = new Markdown.Editor(converter);
		editor.run();
		editPanel = $('#editor');
		editPanel.css('display','none');
		
    	saveButton = $('#save-md');
    	cancelButton = $('#cancel-md');
	});
	
	function create() {
		currentId = 0;
    	editPanel.appendTo($('#addNews'));
    	// empty input fields
    	$('#page-title').val('');
    	$('#wmd-input').val('');
    	editor.refreshPreview();
    	
    	editPanel.slideDown(400);
    	$('#news-create').slideUp(100);
	}

    function edit(id) {
    	currentId = id;
    	
    	// add editor to respective div 
    	var editId = '#edit' + id;
    	editPanel.appendTo($(editId));
    	
    	loadEditData();
    	
    	editPanel.slideDown(400);
    }
  
  	function loadEditData() {
    	var url = $.appBaseUrl + 'members/news/' + currentId;
    	$.ajax({
			url: url
			}).success(function(data) {
				prefillEditor(data);
		});
    }
  	
  	function prefillEditor(data) {
  	// add title and text to editor
    	$('#page-title').val(data['title']);
		var body = (data['body_markdown'] == null || data['body_markdown'] == '') ? data['body'] : data['body_markdown'];
		$('#wmd-input').val(body);
	  	editor.refreshPreview();
  	}
  	
  	function validateInputFields(item) {
		if(item ['title'] == '' || item ['title'] == null ||
			item ['body_markdown'] == '' || item ['body_markdown'] == null) {
			alert('Titel und Text dürfen nicht leer sein.');
			return false;
		} else {
			return true;
		}
	}
    
    function save() {
		var item = {};
        item ['title'] = $('#page-title').val();
        item ['body'] = converter.makeHtml($('#wmd-input').val());
        item ['body_markdown'] = $('#wmd-input').val();
        
        if(validateInputFields(item)) {
        	var url = $.appBaseUrl + 'members/news';
        	if (currentId != 0) url += '/' + currentId;
    		
    		$.ajax({
    			url: url,
    			type: 'POST',
    			data: JSON.stringify(item),
    			dataType: 'json'
    			}).success(function(jqXHR) {
    				console.log('function save, success callback');
    				alert('Eintrag erfolgreich gespeichert');
    				editPanel.slideUp(400);
    		    	$('#news-create').slideDown(100);
    				// unlink div, remove data and click handlers
    				editPanel.remove();
    				location.reload();
    			}).fail(function(jqXHR) {
    				console.log('function save, error callback');
    				alert("Fehler beim Speichern des Eintrages \n"
   						+ "(HTTP " + jqXHR.status + ": " + jqXHR.responseText + ")");
    		});
        }
	}
    
	function cancel() {
		editPanel.slideUp(400);
    	$('#news-create').slideDown(100);
	}

	function deleteEntry(id) {
		if ( confirm('Eintrag wirklich löschen?') ) { 
			$.ajax({
				url: $.appBaseUrl + 'members/news/' + id, 
				method: 'DELETE'
				}).success(function(data) {
					alert('Eintrag erfolgreich gelöscht');
					location.reload();
			});
		}
	}
	
	// 1 - publish, 0 - unpublish
	function publish(id, publish) {
		$.ajax({
			url: $.appBaseUrl + 'members/news/' + id + '/publish/' + publish
			}).success(function(data) {
				if(publish == 1) {
					alert('Eintrag erfolgreich veröffentlicht');
					$('#ad' + id.toString() + ' a')[0].setAttribute('title', 'Veröffentlicht');
					$('#ad' + id.toString() + ' i')[0].setAttribute('class', 'fi-check');
				} else {
					alert('Eintrag erfolgreich zurückgezogen');
					$('#ad' + id.toString() + ' a')[0].setAttribute('title', 'Versteckt');
					$('#ad' + id.toString() + ' i')[0].setAttribute('class', 'fi-x-circle');
				}
				location.reload();
		});
	}
