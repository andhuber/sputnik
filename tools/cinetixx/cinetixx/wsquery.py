# -*- coding: utf-8 -*-
__author__ = 'stefan'

from console_log import eprint
from suds.client import Client
from suds.sax.element import Element
from suds.sax.attribute import Attribute
from pytz import timezone
import datetime 

class WebserviceQuery:
	def __init__( self, config ):
		""" webservice configuration with dict and the follwoing keys:
			* url - webservice base url
			* login - username for webservice
			* password - password for webservice
			* namespace - soap xml namesapce for queries
			* cinema-name - name of the cinema to import data from as known at the cinetixx webservice
			* cinema-city - city of the cinema as set in cinetixx
			* debug - (optional) true to write query results to files
		"""
		url = config['url']
		self.client = Client( url )
		login = Element( 'Login' ).setText( config['username'] )
		pwd = Element( 'Password' ).setText( config['password'] )
		reqsoapheader = Element( 'AuthenticationSoapHeader' )
		reqsoapheader.children = [login, pwd]
		reqsoap_attribute = Attribute( 'xmlns', config['namespace'] )
		reqsoapheader.append(reqsoap_attribute)
		self.client.set_options(soapheaders=reqsoapheader)
		self.cinema_name = config['cinema-name']
		self.cinema_city = config['cinema-city']
		self.sputnikId = None
		self.debug = config.get('debug')
		if not config.get('timezone'):
			config['timezone'] = 'Europe/Berlin'
		self.default_timezone = timezone(config['timezone'])
		
	def get_cinema_id( self ):
		""" find the needed cinema id for the configured cinema to query program and events.
		"""
		if self.sputnikId is None:
			result = self.client.service.GetMandatorCinemas( )
			self.dumpXmlToFile('GetMandatorCinemas.txt', result)
			for cinema in result.Cinemas.DTOCinemaExtended:
				if 'City' in cinema and cinema.City == self.cinema_city:
					if self.cinema_name in cinema.Name:
						self.sputnikId = cinema._CinemaId
						break	
		return self.sputnikId

	def auditoriums_for_cinema( self, cinema_id ):
		""" get an list with all auditoriums and their informations for an given cinema.
		    The id can be get from the method getCinemaId().
		"""
		auditoriums = [ ]
		result = self.client.service.GetAuditoriumsForCinema( cinemaId=cinema_id )
		self.dumpXmlToFile('GetAuditoriumsForCinema_' + str(cinema_id) + '.txt', result)
		for auditorium in result.AuditoriumInformationList.DTOAuditoriumInformation:
			auditoriums.append(auditorium._AuditoriumId)
		return auditoriums
			
	def auditorium_information( self, auditorium ):
		""" get all informations for an given auditorium id
		"""
		result = self.client.service.GetAuditoriumInformation( auditoriumId=auditorium )
		self.dumpXmlToFile('GetAuditoriumInformation_' + str(auditorium) + '.txt', result)
		auditoriumInformation = { }
		auditoriumInformation["id"] = result._AuditoriumId
		auditoriumInformation["name"] = result.Name
		if result.SeatConfigurationList != "":
			auditoriumInformation["numberOfSeats"] = len( result.SeatConfigurationList.keys( ) )
		else: 
			auditoriumInformation["numberOfSeats"] = ""
		if "SoundSystem" in result:
			auditoriumInformation["soundSystem"] = result.SoundSystem
		else: 
			auditoriumInformation["soundSystem"] = ""

		return auditoriumInformation
	
	def get_all_auditoriums( self, cinemaId ):
		""" get an list with all auditoriums for a cinema with all informations from these
		    auditoriums.
		    This method calls auditoriums_for_cinema() and auditorium_information()
		"""
		auditoriums = self.auditoriums_for_cinema( cinemaId )
		auditoriumInfo = [ ]
		for auditorium in auditoriums:
			auditoriumInfo.append( self.auditorium_information( auditorium ) )
		return auditoriumInfo
	
	def get_movie_information( self, mid ):
		""" this method calls the ws method GetMovieInformation for an given movie id
		"""
		result = self.client.service.GetMovieInformation( movieId=mid )
		self.dumpXmlToFile('GetMovieInformation' + str(mid) + '.txt', result)
		movie = { }
		movie["external_id"] = result._MovieId
		aMovie = result.MovieDetails.DTORMovie[0]
		
		# sometime the movie does not have the attributes, sometimes they exists but are None
		if hasattr( aMovie, 'Name' ) and aMovie.Name:
			movie["title"] = aMovie.Name.strip()
		else:
			movie["title"] = ""	
		
		if hasattr( aMovie, 'OriginalName' ) and aMovie.OriginalName:
			movie["original_title"] = aMovie.OriginalName.strip()
		else:
			movie["original_title"] = ""	
		
		
		if hasattr( result, 'Duration' ):
			movie["duration_minutes"] = result.Duration
		else:
			movie["duration_minutes"] = ""
		
		if hasattr( aMovie, 'Rating' ) and aMovie.Rating:
			movie["rating"] = aMovie.Rating.strip()
		else:
			movie["rating"] = ""
		
		if hasattr( aMovie, 'Country' ) and aMovie.Country:
			movie["country"] =  aMovie.Country.strip()
		else:
			movie["country"] = ""

		if hasattr( aMovie, 'Year' ):
			movie["year"] = aMovie.Year
		else:
			movie["year"] = None

		movie["genre"] = [ ]
		
		if hasattr( aMovie, 'Genre' ) and len( aMovie.Genre ) > 0:
			for genre in aMovie.Genre[0]:
				movie["genre"].append( genre.strip() )
		
		# movie["producer"] = ?
		if hasattr( aMovie, 'Distributor' ) and aMovie.Distributor:
			movie["distributor"] = aMovie.Distributor.strip()
		else:
			movie["distributor"] = ""
		
		movie["director"] = [ ]
		movie["cast"] = [ ]
		if hasattr( aMovie, 'CastList' ) and len( aMovie.CastList ) > 0:
			for person in aMovie.CastList[0]:
				# strange at cinetixx - sometimes object without FirstName attribute?!?
				# sometimes Name + FirstName ...
				try:
					movie_key = None
					person_name = None
					if hasattr( person, 'FirstName' ):
						person_name = person.FirstName.strip()
					if hasattr( person, 'Name' ):
						person_name += " " + person.Name.strip()

					if person_name:
						if person.CastTypeKey == 'DIR':
							movie["director"].append(person_name)
						elif person.CastTypeKey == 'ACT':
							movie["cast"].append(person_name)
				except AttributeError as ae:
					eprint( 'Cinetixx unable to supply correct data: ' + str(ae.args) )
		# end of MovieDetails.DTORMovie[0]

		movie["description_short"] = ""
		movie["description"] = ""
		temp_text = ""
		if hasattr( result, 'TextList' ) and len( result.TextList ) > 0:
			for text in result.TextList[0]:
				# cinetixx gives an WEB_TEXT_1 (short) and WEB_TEXT_3 (long together with 1)
				if 'Text' in text:
					if text.Type == 'WEB_TEXT_1':
						movie["description_short"] = text.Text.strip()
					else:
						if temp_text:
							temp_text += " " + text.Text.strip()
						else:
							temp_text = text.Text.strip()
		movie["description"] = movie["description_short"] + " " + temp_text  
		movie["description"] = movie["description"].strip()
		
		if hasattr( result, 'Flag3D' ):
			movie["flag3D"] = result.Flag3D
		else:
			movie["flag3D"] = None
		
		if hasattr( result, 'FlagDigital' ):
			movie["flagDigital"] = result.FlagDigital
		else:
			movie["flagDigital"] = None
		
		# sometimes the links are something like "n/a" or "http://n/a"
		movie["website"] = ""
		if hasattr( result, 'LinkMovieInfo' ) and result.LinkMovieInfo:
			if result.LinkMovieInfo[0:4] == 'http' and not result.LinkMovieInfo == 'http://n/a':
				movie["website"] = result.LinkMovieInfo

		# another location is MovieDetails.Link - check there too
		if not movie.get("website") and hasattr( aMovie, 'Link' ) and aMovie.Link:
			if aMovie.Link[0:4] == 'http' and not aMovie.Link == 'http://n/a':
				movie["website"] = aMovie.Link 
		
		movie["Images"] = [ ]
		if hasattr( result, 'Images' ) and len( result.Images ) > 0:
			for image in result.Images[0]:
				img = { }
				img["external_id"] = image._ImageId
				img["link_url"] = image.Link
				img["is_imported"] = 1
				if image.Key == "WEB_ARTWORK":
					img['is_artwork'] = 1
				else:
					img['is_artwork'] = 0
				movie["Images"].append( img )

		return movie

	# returns movie and movie_version objects with all movie properties and images
	# tested ok
	def get_movie_version( self, eventId ):
		""" This method calls the ws method GetEventInformation to get an movie_version object
		    It does not call the GetMovieInformation method to query base movie data - this must be
		    done manually for all movies needed (to not call getMovieInformation to often)
		"""
		eventInfo = self.client.service.GetEventInformation( eventId=eventId )
		self.dumpXmlToFile('GetEventInformation_' + str(eventId) + '.txt', eventInfo)
		
		m_version = {}
		
		if not hasattr( eventInfo, '_EventId' ):
			eprint( 'MISSING _EVENTID FOR GetEventIformation: ' + str(eventId) )
			self.dumpXmlToFile('GetEventInformation_' + str(eventId) + '.txt', eventInfo, True)
			return None
		
		m_version["external_id"] = eventInfo._EventId

		if hasattr( eventInfo, 'Name' ) and eventInfo.Name:
			m_version["title"] = eventInfo.Name.strip()
		else:
			m_version["title"] = None

		if hasattr( eventInfo, 'ShortName' ) and eventInfo.ShortName:
			m_version["short_name"] = eventInfo.ShortName.strip()
		else:
			m_version["short_name"] = None

		if hasattr( eventInfo, 'Category1' ) and eventInfo.Category1:
			m_version["category"] = eventInfo.Category1.strip()
		else:
			m_version["category"] = None

		if hasattr( eventInfo, 'VersionType' ) and eventInfo.VersionType:
			m_version["version"] = eventInfo.VersionType.strip()
		else:
			m_version["version"] = None

		if hasattr( eventInfo, 'Language' ) and eventInfo.Language:
			m_version["language"] = eventInfo.Language.strip()
			print( self.safe_str(m_version["language"]) )
			if(m_version["language"] == "english/german"):
				m_version["language"] = "Deutsch, Englisch"
		else:
			m_version["language"] = None

		if hasattr( eventInfo, 'Flag3D' ):
			m_version["flag3D"] = eventInfo.Flag3D
		else:
			m_version["flag3D"] = None
		
		if hasattr( eventInfo, 'FlagDigital' ):
			m_version["flagDigital"] = eventInfo.FlagDigital
		else:
			m_version["flagDigital"] = None

		m_version["duration_minutes"] = eventInfo.Duration
		m_version["start_time"] = self._set_timezone(eventInfo.DateFrom)
		m_version["end_time"] = self._set_timezone(eventInfo.DateUntil)

		m_version["description_short"] = None
		m_version["description"] = None
		tmp_text = ""
		for text_tuple in eventInfo.TextList:
			for DTOText in text_tuple[1]:
				if 'Text' in DTOText and not DTOText.Text == 'Dummy':
					if DTOText.Type == "WEB_TEXT_1":
						m_version["description_short"] = DTOText.Text.strip()
					else:
						if tmp_text:
							tmp_text += "\n" + DTOText.Text.strip()
						else:
							tmp_text = DTOText.Text.strip()
		if m_version["description_short"]:
			m_version["description"] = m_version["description_short"] + "\n" + tmp_text
		else:
			m_version["description"] = tmp_text
		m_version["description"] = m_version["description"].strip()
		
		m_version["movie_ids"] = eventInfo.MovieIds[0]

		return m_version
	
	# tested ok	
	def get_movies_for_period( self, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		result = self.client.service.GetEventsForCinema( cinemaId=self.get_cinema_id(), dateFrom=startDate, dateUntil=endDate )
		self.dumpXmlToFile('GetEventsForCinema_' + str(self.get_cinema_id()) + '.txt', result)
				
		events = [ ]	
		
		if result.Events:	
			for event in result.Events.DTOEventShort:
				events.append( event._EventId )
		return events		

	# tested ok
	def get_shows_for_event( self, eventId, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		result = self.client.service.GetShowsForEvent( eventId=eventId, dateFrom=startDate, dateUntil=endDate )
		self.dumpXmlToFile('GetShowsForEvent_' + str(eventId) + '.txt', result)
		shows = [ ]
		
		if result.Shows:	
			for show in result.Shows:
				shows.append( (show[1])[0]._ShowId )
		return shows

	# tested ok
	def get_shows_for_period( self, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		print( "query ws for shows from %s until %s" % (str(startDate), str(endDate)) )
		result = self.client.service.GetShowsForCinema( cinemaId=self.get_cinema_id(), dateFrom=startDate, dateUntil=endDate )
		self.dumpXmlToFile('GetShowsForCinema_' + str(self.get_cinema_id()) + '.txt', result)
		shows = [ ]
		if result.ShowInfoList:
			for entry in result.ShowInfoList[0]:
				try:
					show = { }
					show["external_id"] = entry.ShowId
			 		show["movie_id"] = entry.MovieId
					show["start_time"] = self._set_timezone(entry.Beginning)
					show["auditorium"] = entry.Auditorium
					show["duration_minutes"] = entry.Duration
	
					if hasattr( entry, 'LanguageVersion' ) and entry.LanguageVersion:
						show["lang_version"] = entry.LanguageVersion.strip()
						tmp_str = show["lang_version"].split(",", 1)
						show["version"] = tmp_str[0]
						show["language"] = tmp_str[1].strip()
					else:
						show["lang_version"] = ""
						show["version"] = ""
						show["language"] = ""
					
					# call self.client.service.GetShowInformation( showId=entry.ShowId ) for extra information, 
					# needed to get associated event id 
					resultInfo = self.get_show_information( entry.ShowId )
					if resultInfo:
						show['event'] = resultInfo.EventId
						show["bookable"] = resultInfo.FlagBookable
						# skip rest of data, not needed
					# found unicode in lang_version: e.g. "Englisch/Französisch" - str() does not work there!
					# http://code.activestate.com/recipes/466341-guaranteed-conversion-to-unicode-or-byte-string/
					print( "got show: sid=%s, mid=%s, start=%s, langver=%s" % (str(show["external_id"]), str(show["movie_id"]), str(show["start_time"]), self.safe_str(show["lang_version"])) )
					shows.append( show )
				except Exception as e:
					eprint( "ERROR checking movie with id %s:" % (str(show["movie_id"])), e )
		return shows

	def get_show_information( self, showId ):
		result = self.client.service.GetShowInformation( showId=showId )
		self.dumpXmlToFile('GetShowInformation_' + str(showId) + '.txt', result)
		return result
	
	def dumpXmlToFile(self, filename, xml_str, force_debug=False):
		if force_debug or self.debug:
			f = open('xx_' + filename, 'w')
			f.write( str(xml_str) )
			f.close()
		
	def _set_timezone(self, date):
		if not date or date.tzinfo:
			return date
		tz_dt = self.default_timezone.localize(date, is_dst=None)
		return tz_dt

	# method for debug/console output from http://code.activestate.com/recipes/466341-guaranteed-conversion-to-unicode-or-byte-string/
	def safe_str(self, obj):
		""" return the byte string representation of obj """
		try:
			return str(obj)
		except UnicodeEncodeError:
			# obj is unicode
			return unicode(obj).encode('unicode_escape')

# Testing Section
#import config
#query = WebserviceQuery( config.webservice )
#sputnikId = query.get_cinema_id( )
#query.getAllAuditoriums( cinemaId=sputnikId )

#startDate = datetime.datetime.now( )
#startDate = datetime.datetime.now( ) + datetime.timedelta( days=-7 )
#query.getMoviesForPeriod( startDate, 7 )

#event=1300744728 # 1328914512
#query.getMovieInformation( event )
#query.getShowsForEvent( event, startDate, 20 )
#query.getAllShows( sputnikId, startDate, 7)

#show = 1326929195
#query.getShowInformation(show)
#query.getEventDetails(1329080969) # 1329080969


