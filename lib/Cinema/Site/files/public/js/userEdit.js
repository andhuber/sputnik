var currentId;

var editPanel;
var saveButton; 
var cancelButton;

$( document ).ready(function() {
	editPanel = $('#userEditor');
	editPanel.css('display','none');
	saveButton = $('#save-user');
	cancelButton = $('#cancel-user');
});

function createUser() {
	currentId = 0;
	editPanel.appendTo($('#addUser'));
	clearInputFields();
	editPanel.slideDown(400);
	$('#create-user').slideUp(100);
}

function editUser(id) {
	currentId = id;
	// add editor to respective div 
	var editId = '#edit' + id;
	editPanel.appendTo($(editId));
	clearInputFields();
	getEditData();
	editPanel.slideDown(400);
}
  
function getEditData() {
	var url = $.appBaseUrl + 'members/users/' + currentId;
	$.get(url)
		.done(function(data) {
			$('#userlogin').val(data['login']);
			$('#fullname').val(data['fullname']);
			$('#is_admin').prop('checked', data['is_admin']==1);
			$('#is_author').prop('checked', data['is_author']==1);
		})
		.fail(function(request, status) {
			console.log('getEditData failed: ' + request.status + '/' + request.statusText );
			alert('Fehler bei der Abfrage der Daten vom Server (' + request.status + ').');
		   	editPanel.slideUp(400);
			$('#create-user').slideDown(100);
		});
}

function saveUser() {
	var item = {};
	item['login'] = $('#userlogin').val();
	if(item['login']  == '' || item['login'] == null) {
		alert('Bitte Usernamen angeben!');
		return;
	}
	item['fullname'] = $('#fullname').val();
	item['is_admin'] = $('#is_admin').is(':checked');
	item['is_author'] = $('#is_author').is(':checked');
	if ( currentId == 0 ) {
		if ( !checkPasswords() ) return;
		item['password'] = $('#pwnew_1').val();
	}
	else {
		if ( $('#pwnew_1').val() != '' ) {
			if ( !checkPasswords() ) return;
			savePassword( currentId, $('#pwnew_1').val() )
		}
	}

	var url = $.appBaseUrl + 'members/users';
	if (currentId != 0) url += '/' + currentId;
	
	$.ajax({
		url: url,
		type: "POST",
		data: JSON.stringify(item),
		dataType: 'json'
		}).done(function(data) {
			alert('Nutzer erfolgreich gespeichert');
			console.log('function save, success callback');
			editPanel.slideUp(400);
			$('#create-user').slideDown(100);
			editPanel.remove();
			// update user in list with its new data
			if ( currentId == 0) {
				$('#userList').append( getUserHtmlEntry(data) );
			}
			else {
				$('#ad' + currentId).replace( getUserHtmlEntry(data) );
			}
		}).fail(function(req, status) {
			if(req.status == 409) {
				alert("Dieser User existiert bereits. Bitte anderen Login verwenden!");
			} else {
				console.log('function save, error callback: ' + req.status);
				alert('Speichern des Nutzer gescheitet \n(HTTP ' 
						+ req.status + ': ' + req.statusText + ')');
			}
		});
}


function cancelUser() {
	editPanel.slideUp(400);
	$('#create-user').slideDown(100);
	clearInputFields();
}


function deleteUser(id) {
	if ( confirm('Nutzer wirklich löschen?') ) { 
		$.ajax({
			url: $.appBaseUrl + 'members/users/' + id + '.json', 
			method: 'DELETE'
			}).done(function(data) {
				alert('Nutzer erfolgreich gelöscht');
				$('#ad' + id).remove();
			}).fail(function(req, status){
				alert('Fehler: Nutzer konnte nicht gelöscht werden. (HTTP ' + req.status +')');
			});
	}
}


function clearInputFields() {
	$('#userlogin').val('');
	$('#fullname').val('');
	$('#is_admin').prop('checked', false);
	$('#is_author').prop('checked', false);
	$('#pwnew_1').val('');
	$('#pwnew_2').val('');
}


function savePassword(id, pw) {
	$.post( $.appBaseUrl + 'members/users/' + id + '/password', 
		{'password': pw }
		).done(function(data) {
			alert('Nutzer erfolgreich gelöscht');
			$('#ad' + id).remove();
		}).fail(function(request, ret){
			alert('Update des Passwortes fehlgeschlagen \(HTTP ' 
					+ request.status + '/' + request.statusText + ')');
	});
}


function checkPasswords() {
	var p1 = $('#pwnew_1').val();
	var p2 = $('#pwnew_2').val();
	if ( ! p1 === p2 || p1.trim().length == 0 ) {
		alert('Beide Passwörter müssen überein stimmen und dürfen nicht leer sein!');
		$('#pwnew_1').focus();
		return false;
	}
	return true;
}


function getUserHtmlEntry(data) {
	var strAdmin = (data['is_admin'] ? '<em class="glyph-list">Admin</em>' : '' );
	strAdmin += (data['is_author'] ? '<em class="glyph-list">Author</em>' : '' );
	var aEditLink = $(document.createElement('a'))
		.attr( {href:'#', onclick: 'editUser(' + data['user_id'] + ')' } )
		.append('<i class="glyph-list fi-pencil"></i>');
	var aDelLink = $(document.createElement('a'))
		.attr( {href:'#', onclick: 'deleteUser(' + data['user_id'] + ')' } )
		.append('<i class="glyph-list fi-trash"></i>');
	var divEdit = $(document.createElement('div'))
		.attr( {id: 'edit' + data['user_id']} );
	var t = $(document.createElement('div')).attr( {id: 'ad' + data['user_id']} );
	t.append( "<span>" + data['login'] + ' (' + data['fullname'] + ')' + "</span>",	
		strAdmin, aEditLink, aDelLink, divEdit, "<br/>"); 
	return t;
}