$(function(root) {
	// var $ = $ || root.jQuery || root.Zepto;
	var programSidebar = {};
	if (typeof module !== 'undefined' && module.exports) {
		module.exports = programSidebar;
	} else {
		if ($) {
			$.programSidebar = $.programSidebar || programSidebar;
		}
	}

	programSidebar.numDays = 3;

	programSidebar.init = function(numDays) {
		this.numDays = numDays;
	};

	programSidebar.storeNavProgramDay = function(panel) {
		if (typeof(Storage) !== "undefined") {
			sessionStorage.navProgramPanel = panel;
		}
	};

	programSidebar.restoreNavProgramDay = function() {
		if (typeof(Storage) !== "undefined") {
			var panel = sessionStorage.navProgramPanel;
			if ( typeof(panel) !== "undefined" ) {
				// first day is active by default
				var panelId = panel.substring(8);
				if ( panelId >= this.numDays ) {
					this.navProgramNext(panelId);
				}
				// only if in 1st panel and not 1st day
				else if ( panelId != 0 ) {
					var tab = 'tabPrg' + panelId;
					$('#tabPrg0').removeClass('is-active').children('a').attr('aria-selected', 'false');
					$('#panelPrg0').removeClass('is-active').attr('aria-hidden', 'true');
					$('#' + tab).addClass('is-active').children('a').attr('aria-selected', 'true');
					$('#' + panel).addClass('is-active').attr('aria-hidden', 'false');
				}
			}
		}
	};

	programSidebar.navProgramPrevious = function(idDay) {
		this.storeNavProgramDay('panelPrg' + idDay);
		var elem = $('#tabPrg' + idDay);
		var panel = $('#panelPrg' + idDay);
		//var arrowPrev = elem.prevAll('.mcr-movielist-prev-next:first').removeClass('hide');
		var arrowNext = elem.next('.mcr-movielist-prev-next').removeClass('hide');
		// hide everything after..
		this.removeActiveTabs( arrowNext.nextAll().addClass('hide') );
		this.removeActivePanels( panel.nextAll().addClass('hide') );
		// show all days before up to previous arrow
		var showDays = elem.prevUntil('.mcr-movielist-prev-next').removeClass('hide');
		this.removeActiveTabs( showDays );
		// show '<' too if not at the start
		showDays.last().prev('.mcr-movielist-prev-next').removeClass('hide');

		this.addActiveTab( elem.removeClass('hide') );
		this.addActivePanel( panel.removeClass('hide') );
		// remove hidden attr from other panels currently available to display without next/prev
		// workaround for ie?
		var i = idDay;
		for ( ;--i >= (idDay-showDays.length); ) {
			$('#panelPrg' + i).removeClass('hide')
		}
	};

	programSidebar.navProgramNext = function(idDay) {
		this.storeNavProgramDay('panelPrg' + idDay);
		var elem = $('#tabPrg' + idDay).removeClass('hide');
		var panel = $('#panelPrg' + idDay);
		var arrowNext = elem.nextAll('.mcr-movielist-prev-next:first').removeClass('hide');
		var arrowPrev = elem.prevAll('.mcr-movielist-prev-next:first').removeClass('hide');
		// show from here
		var idShow = Math.floor(idDay / this.numDays) * this.numDays;
		var idShowLast = idShow + this.numDays;
		for ( ; idShow < idShowLast; ++idShow ) {
			$('#panelPrg' + idShow).removeClass('hide');
		}

		arrowPrev.nextUntil('.mcr-movielist-prev-next').removeClass('hide');
		this.addActiveTab( elem );
		this.addActivePanel( panel );

		// hide everything before
		this.removeActiveTabs( arrowPrev.prevAll().addClass('hide') );
		this.removeActivePanels( panel.prevAll().addClass('hide') );
		// hide everything after
		arrowNext.nextAll().addClass('hide');
	};

	programSidebar.removeActiveTabs = function(elemList) {
		elemList.filter('.is-active').removeClass('is-active').children('a').attr('aria-selected', 'false');
	};

	programSidebar.removeActivePanels = function(elemList) {
		elemList.filter('.is-active').removeClass('is-active').attr('aria-hidden', 'true')
	};

	programSidebar.addActiveTab = function(elem) {
		elem.addClass('is-active').children('a').attr('aria-selected', 'true');
	};

	programSidebar.addActivePanel = function(elem) {
		elem.addClass('is-active').attr('aria-hidden', 'false');
	};

	$('#tabPrgDays').on('change.zf.tabs', function(event, tab) {
		$.programSidebar.storeNavProgramDay(tab.find('a').attr('href').substring(1));
	});

	programSidebar.restoreNavProgramDay();
});
