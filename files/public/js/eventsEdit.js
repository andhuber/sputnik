var currentId = 0;
var imageUploadUrl;

var editPanel;
var saveButton;
var cancelButton;

var converter;
var editor;

$( document ).ready(function() {
  editPanel = $('#editor');
  editPanel.css('display', 'none');

  // add click handlers to buttons
  saveButton = $('#save-md');
  cancelButton = $('#cancel-md');

  $('#imageEditor').css('display', 'none');

  converter = new Markdown.Converter();
  editor = new Markdown.Editor(converter);
  editor.run();
  hideImageButtons();
});

function hideImageButtons() {
  $('#wmd-image-button').css('display','none');
  $('#wmd-imageDB-button').css('display','none');
}

function clearPreview() {
  $('#editor input').val('');
  $('#editor textarea').val('');
  $('.adm-error-input, .adm-error').empty();
  $('#imageEditor').hide();
  // removeImagePreview();
}

function editEvent(id) {
  currentId = id;
  // add editor to respective div
  var editId = '#edit' + currentId;
  editPanel.appendTo($(editId));
  clearPreview();
  getEditData();

  // prepare for image preview
  $('#imageEditor :input').val('');
    editPanel.slideDown(400);
}

// put correct values in all fields
function getEditData() {
  var url = $.appBaseUrl + 'members/program/events/' + currentId;
  $.ajax({
    url: url
    }).success(function(data) {
      $('#preview').empty();
      displayImages(data);

      $('#title').val(data['title']);
      $('#wmd-input').val(data['description']);
      $('#start_time').val(data['start_time']);
      $('#end_time').val(data['end_time']);
      $('#duration').val(data['duration']);

      prepareEditor(data);
  });
}

function prepareEditor(data) {
  // show given content in input textarea
  var html = $('#wmd-input').val();
  $('#wmd-input').val(toMarkdown(html));
  $('#markdown-wrapper').css('display', 'block');
    editor.refreshPreview();
}

function cancel() {
  editPanel.slideUp(400);
  currentId = 0;
}

function save() {
  data = {};
    data['title'] = $('#title').val();
    data['duration'] = $('#duration').val();
    data['description'] = converter.makeHtml($('#wmd-input').val());

    if (validateInputFields(data)) {
    $.ajax({
      url: $.appBaseUrl + 'members/program/events/' + currentId,
      type: 'PUT',
      data: JSON.stringify(data),
      dataType: 'json'
      }).success(function(data) {
        alert('Eintrag erfolgreich gespeichert');
        console.log('function save, success callback');
        editPanel.slideUp(600);
        editPanel.remove();
        location.reload();
      }).fail(function(jqXHR) {
        console.log('function save, error callback');
        if (jqXHR.status == 400) {
          var errmsg = jqXHR.responseJSON['messages'];
          $('.adm-error-input, .adm-error').empty();
          for (var key in errmsg) {
            if (errmsg.hasOwnProperty(key)) {
              $('#error_' + key).text(errmsg[key]);
            }
          }
        }
        else {
          alert('Fehler beim Speichern des Eintrages \n'
              + '(HTTP ' + jqXHR.status + ': ' + jqXHR.responseText + ')');
        }
      });
    }
}

// 1 - publish, 0 - unpublish
function publish(id, publish) {
  $.ajax({
    url: $.appBaseUrl + 'members/program/events/' + id + '/publish/' + publish,
    type: 'PUT'
    }).success(function(data) {
      var a = $('#ad' + id.toString() + ' a')[0];
      if (publish == 1) {
        alert('Eintrag erfolgreich veröffentlicht');
        a.setAttribute('title', 'Veröffentlicht');
        a.setAttribute('href', 'javascript:publish(' + id + ',0)');
        $('#ad' + id.toString() + ' i')[0].setAttribute('class', 'fi-check');
      }
      else {
        alert('Eintrag erfolgreich zurückgezogen');
        a.setAttribute('title', 'Versteckt');
        a.setAttribute('href', 'javascript:publish(' + id + ',1)');
        $('#ad' + id.toString() + ' i')[0].setAttribute('class', 'fi-x-circle');
      }
  });
}

function reloadImages() {
  var url = $.appBaseUrl + 'members/events/' + currentId + '/images';
  $.ajax({
    url: url
    }).success(function(data) {
      displayImages(data);
  });
}

function displayImages(data) {
  $('#images').empty();
  var liAdd = $('<li>');

  // append images
  if (data['images'] != null) {
    $.each(data['images'], function(index, value) {
      var img = $('<img />').attr({
              'src': value['link_url'],
              'width': '100px',
              'draggable': true,
              'ondragstart': 'dragImg(event)'
          });
      $('#images').append( $('<li>').append(img) );
    });

    var delBtn = $('<button />', {
      text: 'Bilder löschen',
      onclick: 'openDeleteImages()',
      class: 'small info'
    });
    liAdd.append(delBtn);
  }
  // .. and link to add more
  var addBtn = $('<button />', {
    text: 'Neues Bild hinzufügen',
    onclick: 'addImage()',
    class: 'small info'
  });
  liAdd.prepend(addBtn );
  $('#images').append(liAdd);
}

function addImage() {
  var editId = '#edit' + currentId;
  imageUploadUrl = $.appBaseUrl + 'members/events/' + currentId + '/images/upload';
  $('#fileupload').attr('action', imageUploadUrl);
  $('#save-img').css('display', 'none');
  $('#imageEditor').prependTo($(editId));
  $('#imageEditor').slideDown(400);
}

function preview() {
//    TODO: check with regex if it is a valid url
  if ($('#image_url').val().length > 0) {
    $('#preview').empty();
    var src = $('#image_url').val();
      var previewImg = $('<img />').attr({
            'src': src,
            'width': '200px'
        });
      $('#preview').append(previewImg);
      $('#save-img').css('display', 'inline');
  }
  else {
    alert('Bitte URL eingeben!');
  }
}

function closeEditor() {
  $('#imageEditor').slideUp(400);
  $('#image_url').val('');
  // reset upload form
  $('#fileupload').html($('#fileupload').html());
  $('#preview').empty();
  $('#save-img').css('display', 'none');
}

// saves external image with provided URL
function saveImage() {
  data = {};
  data['url'] = $('#image_url').val();

  $.ajax({
    url: $.appBaseUrl + 'members/events/' + currentId + '/images',
    type: 'POST',
    data: JSON.stringify(data),
    dataType: 'json'
    }).success(function(data) {
      alert('Bild erfolgreich gespeichert');
      $('#imageEditor').hide();
      $('#preview').empty();
      $('#save-img').css('display', 'none');
      reloadImages();
  });
}

function validateInputFields(data) {
  if (data['title'] == '' || data['title'] == null ||
      data['duration'] == '' || data['duration'] == null ) {
    alert('Die Felder mit Titel und Dauer dürfen nicht leer sein.');
    return false;
  }
  else {
    return true;
  }
}

//
// Handling for delete images modal dialog
// =======================================
//
// loads all urls from the current #images list and adds them to the modal dialog
function showDeleteImages() {
  var deleteList = $('#deleteImageList').empty();
  $.each($('#images img'), function(index, value) {
    var url = value.getAttribute('src');
    if (url.substring(0,4) === 'http' || url.substring(0, 1) === '/') {
      var check = $('<input>').attr({
        'type': 'checkbox',
        'name': 'logo',
        'value': url,
        'id': 'image_movie_check_' + index
      });
      var img = $('<img />').attr({
        'src': url,
        'width': '100px',
        'class': 'glyph-list'
      });
      var label = $('<label/>').attr({
        'for': 'image_movie_check_' + index
      });
      deleteList.append( $('<li style="padding:10px;"/>').append(check, label.append(img)) );
    }
  });
}

// checks all images in the modal, deletes the selected ones
function deleteSelectedImages() {
  if ( confirm('Bilder wirklich löschen?') ) {
    var promises = [];
    $.each($('#deleteImageList li'), function(index, value) {
      var check = this.getElementsByTagName('input')[0];
      if ( check.checked ) {
        promises.push( deleteImageByUrl(check.getAttribute('value')) );
      }
    });

    $.when.apply(undefined, promises).then(function() {
      // reload image list - wait for ajax completion
      console.log('delete done - reload images');
      reloadImages();
      $('#deleteImagesModal').foundation('reveal', 'close');
    }, function(jqXHDR) {
      // failure
      reloadImages();
      alert('Leider konnten nicht alle Bilder gelöscht werden.\n' +
        'HTTP ' + jqXHDR.status + ', Text: ' + jqXHDR.response );
    });
  }
}

function deleteImageByUrl(url) {
  var data = {};
  data['url'] = url;

  return $.ajax({
    url: $.appBaseUrl + 'members/events/' + currentId + '/images',
    type: 'DELETE',
    data: JSON.stringify(data),
    dataType: 'json'
  }).success(function(data) {
    console.log('Bild gelöscht: ' + url);
  });
}

function cancelDeleteImages() {
  $('#deleteImagesModal').foundation('reveal', 'close');
}

function openDeleteImages() {
  showDeleteImages();
  $('#deleteImagesModal').foundation('reveal', 'open');
}
