$(function () {
    'use strict';
    
    $('#upload_cancel').hide();
    $('#date').val('');
    
    $('#datepicker').fdatepicker({
		format : 'dd.mm.yyyy',
		disableDblClickSelection : true,
		onRender : function(date) {
			return isThursday(date) ? '' : 'disabled';
		}
	}).on('changeDate', function(ev) {
		$('#date').val(ev.date.valueOf());
		$('#date_display').text("Filmwoche ab " + ev.date.toLocaleDateString());
	}); 
    
    $('#fileupload').fileupload({
    	autoUpload: false,
        dataType: 'json',
        maxFileSize: 5000000,
        acceptFileTypes: /(\.|\/)(pdf)$/i,
        add: function (e, data) {
        	$('#upload_cancel').show();
        	$('#file_display').text(data.files[0].name);
        	$('#upload').off('click')
        		.on('click', function() {
	        		if(checkUploadForm()) {
	        			data.submit();
	        		}
        	});
        	$('#cancel').off('click')
        		.on('click', function() {
        			resetUploadForm();
        		});
        },
        done: function (e, data) {
            alert('Upload erfolgreich.');
            displayFlyers();
        },
        error: function(e, data) {
        	alert('Fehler: ' + e.responseText)
        },
        always: function() {
        	resetUploadForm();
        }
    });
    displayFlyers();
});

function displayFlyers() {
	var url = $.appBaseUrl + 'members/admin/flyerdisplay';
	$('#flyers').empty();
	$.get( url, function(data) {
      toggleFlyerHeading(data);
	  $.each(data, function(key, value) {
		  var flyer = $('<a>').attr('href', value).attr('download', '');
		  var filename = value.substr(value.lastIndexOf("/") + 1)
		  flyer.text(filename);
		  $('#flyers').append($('<div>')).append(flyer);
	  });
	});
}

function toggleYearSelection() {
	var form = $('#flyers_from_year');
	if ( form.children().length == 0 ) {
		var currentYear = new Date().getFullYear();
		for(var i = 0; i <3; i++) {
			var input = $("<input type='radio' name='year'>");
			input.val(currentYear - i).click(function() {
				form.submit();
			});
			$("<label />", {
				  appendTo: form,
				  append: [input, currentYear - i] 
			});
		}
	} else {
		form.empty();
	}
}

function toggleFlyerHeading(data) {
  var heading = $('#flyers_heading');
  if(data.length == 0) {
	  heading.hide();
  } else {
	  heading.show(); 
  }
}

function resetUploadForm() {
	$('#upload_cancel').hide();
	// uncheck checkbox, empty date and file input
	$('#fileupload')[0].reset();
	$('#override').prop("checked", false);
	$('#file_display').text('');
	$('#date_display').text('Filmwoche wählen (Start)');
	$('#datepicker').fdatepicker('update', new Date());
	$('#date').val('');
}

function checkUploadForm() {
	if(!$('#file_display').text() || !$('#date').val()) {
		alert('Datei und Datum für Upload erforderlich.');
		return false;
	} else {
		return true;
	}
}

function isThursday(date) {
	return date.getDay() == 4;
}