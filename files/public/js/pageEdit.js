let converter;
let editor;

let currentEditMode;
let currentId = 0;

let editPanel;
let saveButton;
let cancelButton;
let switchButton;
let previewButton;

let imageCallback;

$( document ).ready(function() {
    converter = new Markdown.Converter();
    editor = new Markdown.Editor(converter);
    editor.run();
    editPanel = $('#editor');
    editPanel.css('display', 'none');

    saveButton = $('#save-md');
    cancelButton = $('#cancel-md');
    switchButton = $('#switch-md');
    previewButton = $('#preview-md');
});


function create() {
    currentId = 0;
    currentEditMode = 'markdown';

    // place editor
    editPanel.appendTo($('#addPage'));

    // make sure everything is empty
    $('#page-title').val('');
    $('#page-url').val('');
    $('#wmd-input').val('');
    $('#html-preview').empty();

    // show markdown parts, hide html parts
    $('#html-wrapper').css('display', 'none');
    $('#markdown-wrapper').css('display', 'block');

    previewButton.css('display', 'none');
    switchButton.text('Zum HTML-Editor');

    editor.refreshPreview();
    editPanel.slideDown(400);
    $('#page-create').slideUp(100);
}

function edit(id) {
    currentId = id;

    // add editor to respective div
    const editId = '#edit' + id;
    editPanel.appendTo($(editId));
    loadEditData();
    editPanel.slideDown(400);
}

function loadEditData() {
    $.ajax({
        url: $.appBaseUrl + 'members/pages/' + currentId
    }).done(function(data) {
        prepareEditor(data);
    });
}

function prepareEditor(data) {
    // add title and text to editor
    $('#page-title').val(data['title']);
    $('#page-url').val(data['url']);

    // use markdown editor
    if (data['body_markdown']) {
        prepareForMarkdownMode(data['body_markdown']);
    }
    // use html editor
    else {
        prepareForHTMLMode(data['body']);
    }
    editor.refreshPreview();
}

function cancel() {
    editPanel.slideUp(400);
    $('#page-create').slideDown(100);
}

function getInputValues() {
    const item = {};
    item ['title'] = $('#page-title').val();

    let url = $('#page-url').val().toLowerCase();
    // check if url starts with '/' - if not add
    if (url.substring(0, 1) !== '/') {
        url = '/' + url;
    }
    item ['url'] = url;

    // different values for html vs. markdown (default) input
    if (currentEditMode === 'html') {
        item ['body'] = $('#html-input').val();
        item ['body_markdown'] = '';
    }
    else {
        const markdownInput = $('#wmd-input');
        item ['body'] = converter.makeHtml(markdownInput.val());
        item ['body_markdown'] = markdownInput.val();
    }
    return item;
}

function validateInputFields(item) {
    let inputIsValid = true;
    if (item ['title'] == '' || item ['title'] == null ||
        item ['url'] == '' || item ['url'] == null || item ['url'] == '/' ||
        ((item ['body'] == '' || item ['body'] == null) &&
            (item ['body_markdown'] == '' || item ['body_markdown'] == null))) {
        alert('Die Felder für Titel, URL und Seitentext dürfen nicht leer sein.');
        inputIsValid = false;
    }
    return inputIsValid;
}

function save() {
    const item = getInputValues();

    if (validateInputFields(item)) {
        let url = $.appBaseUrl + 'members/pages';
        if (currentId !== 0) url += '/' + currentId;

        $.ajax({
            url: url,
            type: 'POST',
            data: JSON.stringify(item),
            dataType: 'json'
        }).done(function(data) {
            alert('Eintrag erfolgreich gespeichert');
            editPanel.slideUp(400);
            $('#page-create').slideDown(100);
            // unlink div, remove data and click handlers
            editPanel.remove();
            // reload page
            location.reload();
        }).fail(function(data) {
            if (data.status === 409) {
                alert('Diese URL existiert bereits. Bitte andere verwenden!');
            }
        });
    }
}

// 1 - publish, 0 - unpublish
function publish(id, publish) {
    $.ajax({
        url: $.appBaseUrl + 'members/pages/' + id + '/publish/' + publish
    }).done(function(data) {
        if (publish === 1) {
            alert('Seite erfolgreich veröffentlicht');
        }
        else {
            alert('Seite erfolgreich deaktiviert');
        }
        location.reload();
    });
}

function deletePage(id) {
    if ( confirm('Seite wirklich löschen?') ) {
        $.ajax({
            url: $.appBaseUrl + 'members/pages/' + id + '/delete',
            type: 'DELETE'
        }).done(function(data) {
            alert('Seite erfolgreich gelöscht');
            location.reload();
        });
    }
}

function prepareForHTMLMode(content) {
    currentEditMode = 'html';

    $('#html-input').val(content);
    $('#wmd-input').val('');
    $('#html-wrapper').css('display', 'block');
    $('#markdown-wrapper').css('display', 'none');
    $('#html-preview').empty();

    previewButton.css('display', 'inline');
    switchButton.text('Zum Markdown-Editor');
}

function prepareForMarkdownMode(content) {
    currentEditMode = 'markdown';

    // show given content in input textarea
    $('#wmd-input').val(content);
    $('#html-input').val('');
    $('#html-wrapper').css('display', 'none');
    $('#markdown-wrapper').css('display', 'block');
    $('#html-preview').empty();

    previewButton.css('display', 'none');
    switchButton.text('Zum HTML-Editor');
}

function switchEditMode() {
    if (currentEditMode === 'markdown') {
        // convert text to html and show in input textarea, empty preview
        const html = converter.makeHtml($('#wmd-input').val());
        prepareForHTMLMode(html);
    }
    else if (currentEditMode === 'html') {
        // user needs to confirm he knows what he is doing
        const check = confirm('Wollen Sie wirklich zurück zum Markdown-Editor wechseln? Es könnte Verluste geben.');
        if (check === false) {
            history.back();
        }
        else {
            // convert html content to markdown
            const markdown = toMarkdown($('#html-input').val());
            prepareForMarkdownMode(markdown);
        }
    }
}

function showPreview() {
    const htmlPreview = $('#html-preview');
    htmlPreview.empty();
    const htmlString = $('#html-input').val();
    const html = $.parseHTML(htmlString);
    htmlPreview.append(html);
}

function loadImages() {
    $.ajax({
        url: $.appBaseUrl + 'members/cms/images'
    }).done(function(data) {
        const imgDisplay = $('#imageDisplay');
        imgDisplay.empty();
        if (data.length > 0) {
            // show button and all images from 'data'
            $('#img-md').css('display', 'block');
            $.each(data, function(key, value) {
                const label = $('<label>').attr({
                    'for': 'img-' + value
                });
                const src = '/thumb/' + value;
                const img = $('<img />').attr({
                    'src': src
                });
                label.prepend(img);
                const radio = $('<input>').attr({
                    'id': 'img-' + value,
                    'type': 'radio',
                    'value': value,
                    'name': 'imgSelection'
                });
                const div = $('<div class="columns small-4 medium-3 large-2"></div>')
                    .prepend($('<div class="callout" data-equilizer-watch></div>')
                        .prepend(radio, $('<br/>'), label));
                imgDisplay.prepend(div);
            });
        }
        else {
            // hide button, show text only
            $('#img-md').css('display', 'none');
            const paragraph = $('<p>');
            paragraph.text('Momentan sind keine Bilder auf dem Server. Bitte laden Sie Bilder hoch!');
            imgDisplay.prepend(paragraph);
        }
    });
}

/** programmatically click the button to open the image selection modal dialog, calling the
 *  given function on close.
 *  @param {function} fn callback function after modal dialog is closed
 */
function imageSelectModal(fn) {
    imageCallback = fn;
    $('#triggerModal')[0].click();
}

/** get all ids for selected images and close the modal dialog */
function includeImage() {
    const selected = $('input[name=imgSelection]:checked');
    if (selected.length === 0) {
        alert('Bitte wählen Sie ein Bild aus!');
    }
    else {
        const img = selected.val();
        if (!window.location.origin) {
            window.location.origin = window.location.protocol + '//' + window.location.host;
        }
        const url = window.location.origin + '/image/' + img;
        $('#imageDbModal').foundation('close');
        if (typeof imageCallback != 'undefined') {
            imageCallback(url);
            imageCallback = undefined;
        }
    }
}
