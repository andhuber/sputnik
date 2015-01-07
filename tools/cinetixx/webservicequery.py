#!/usr/bin/python
import config
from suds.client import Client
from suds.sax.element import Element
from suds.sax.attribute import Attribute
import datetime 

class WebserviceQuery:
	def __init__( self, config ):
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
		
	def getSputnikId( self ):
		if self.sputnikId is None:
			result = self.client.service.GetMandatorCinemas( )
			self.dumpXmlToFile('GetMandatorCinemas.txt', result)
			for cinema in result.Cinemas.DTOCinemaExtended:
				if 'City' in cinema and cinema.City == self.cinema_city:
					if self.cinema_name in cinema.Name:
						self.sputnikId = cinema._CinemaId
						break	
		return self.sputnikId

	def auditoriumsForCinema( self, sputnikId ):
		auditoriums = [ ]
		result = self.client.service.GetAuditoriumsForCinema( cinemaId=sputnikId )
		self.dumpXmlToFile('GetAuditoriumsForCinema_' + str(sputnikId) + '.txt', result)
		for auditorium in result.AuditoriumInformationList.DTOAuditoriumInformation:
			auditoriums.append(auditorium._AuditoriumId)
		return auditoriums
			
	def auditoriumInformation( self, auditorium ):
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
	
	def getAllAuditoriums( self, cinemaId ):
		auditoriums = self.auditoriumsForCinema( cinemaId )
		auditoriumInfo = [ ]
		for auditorium in auditoriums:
			auditoriumInfo.append( self.auditoriumInformation( auditorium ) )
		return auditoriumInfo
	
	def getMovieInformation( self, mid ):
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
		
		# movie["originalTitle"] = aMovie.OriginalName
		
		if hasattr( result, 'Duration' ):
			movie["durationMinutes"] = result.Duration
		else:
			movie["durationMinutes"] = ""
		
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
		
		# movie["descriptionShort"] = ?
		
		movie["descriptionLong"] = ""
		if hasattr( result, 'TextList' ) and len( result.TextList ) > 0:
			for text in result.TextList[0]:
				movie["descriptionLong"]  = movie["descriptionLong"] + " " + text.Text.strip()

		# movie["producer"] = ?
		if hasattr( aMovie, 'Distributor' ) and aMovie.Distributor:
			movie["distributor"] = aMovie.Distributor.strip()
		else:
			movie["distributor"] = ""
		
		movie["director"] = [ ]
		movie["cast"] = [ ]
		if hasattr( aMovie, 'CastList' ) and len( aMovie.CastList ) > 0:
			for person in aMovie.CastList[0]:
				# bug at cinetixx - sometimes object without FirstName attribute?!?
				# sometimes Name + FirstName ....
				try:
					movie_key = None
					person_name = None
					if hasattr( person, 'FirstName' ):
						person_name = person.FirstName.strip()
					if hasattr( person, 'Name' ):
						person_name += " " + person.Name.strip()

					if person.CastTypeKey == "DIR":
						movie_key = "director"
					elif person.CastTypeKey == "ACT":
						movie_key = "cast"
					
					if movie_key:
						if not movie.get( movie_key ):
							movie[movie_key] = person_name
						else:
							movie[movie_key] += ", " + person_name
						
				except AttributeError as ae:
					print 'Cinetixx unable to supply correct data: ' + str(ae.args)
		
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
				img["link"] = image.Link
				movie["Images"].append( img )

		return movie

	# returns movie object with all movie properties and images
	# tested ok
	def getMovies( self, eventId ):
		eventInfo = self.client.service.GetEventInformation( eventId=eventId )
		self.dumpXmlToFile('GetEventInformation_' + str(eventId) + '.txt', eventInfo)
		movieIds = eventInfo.MovieIds[0]
		movies = [ ]
		for mid in movieIds:
			movie = self.getMovieInformation( mid )
			if not (movie.get('title') == 'DUMMY' and movie.get('country') == ''):
				movies.append( movie )
		return movies
	
	# tested ok	
	def getMoviesForPeriod( self, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		result = self.client.service.GetEventsForCinema( cinemaId=self.getSputnikId(), dateFrom=startDate, dateUntil=endDate )
		self.dumpXmlToFile('GetEventsForCinema_' + str(self.getSputnikId()) + '.txt', result)
				
		events = [ ]	
		
		if result.Events != "":	
			for event in result.Events.DTOEventShort:
				events.append( event._EventId )
		return events		

	# tested ok
	def getShowsForEvent( self, eventId, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		result = self.client.service.GetShowsForEvent( eventId=eventId, dateFrom=startDate, dateUntil=endDate )
		self.dumpXmlToFile('GetShowsForEvent_' + str(eventId) + '.txt', result)
		shows = [ ]
		
		if result.Shows != "":	
			for show in result.Shows:
				shows.append( (show[1])[0]._ShowId )
		return shows

	# tested ok
	def getAllShows( self, sputnik, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		result = self.client.service.GetShowsForCinema( cinemaId=sputnik, dateFrom=startDate, dateUntil=endDate )
		self.dumpXmlToFile('GetShowsForCinema_' + str(sputnik) + '.txt', result)
		shows = [ ]
		if result.ShowInfoList != "":
			for entry in result.ShowInfoList[0]:
				show = { }
				show["external_id"] = entry.ShowId
		 		show["movie"] = entry.MovieId
				show["startTime"] = entry.Beginning
				show["auditorium"] = entry.Auditorium
				show["duration"] = entry.Duration
				
				version = entry.LanguageVersion.lower()
				if 'd' in version and 'deutsch' in version: 
					show["version"] = 'D'	
				elif 'omu' in version:
					show["version"] = 'OmU'
				elif 'omengu' in version: 
					show["version"] = 'OmengU'
				elif 'omspu' in version: 
					show["version"] = 'OmspU'
				else:
					show["version"] = 'OV'

				# call self.client.service.GetShowInformation( showId=entry.ShowId ) for extra information, 
				# needed to get associated event id 
				resultInfo = self.getShowInformation( entry.ShowId )
				if resultInfo:
					show['event'] = resultInfo.EventId
					# skip rest of data, not needed
					
				shows.append( show )
		return shows

	# tested ok
	def getEventDetails( self, eventId ):
		result = self.client.service.GetEventInformation( eventId=eventId )
		self.dumpXmlToFile('GetEventInformation_' + str(eventId) + '.txt', result)
		event = { }
		event["external_id"] = result._EventId
 		event["title"] = result.Name.strip()
		event["startTime"] = result.DateFrom
		event["endTime"] = result.DateUntil
		event["durationMinutes"] = result.Duration
		for text_tuple in result.TextList:
			for DTOText in text_tuple[1]:
				if 'Text' in DTOText and not DTOText.Text == 'Dummy':
					if event.get("description"):
						event["description"] += "\n\n" + DTOText.Text.strip()
					else:
						event["description"] = DTOText.Text.strip()
		if result.MovieIds and result.MovieIds.long:
			event["movies"] = result.MovieIds.long
		return event

	def getShowInformation( self, showId ):
		result = self.client.service.GetShowInformation( showId=showId )
		self.dumpXmlToFile('GetShowInformation_' + str(showId) + '.txt', result)
		return result
	
	def dumpXmlToFile(self, filename, xml_str):
		if self.debug:
			f = open('xx_' + filename, 'w')
			f.write( str(xml_str) )
			f.close()
		
# Testing Section
#query = WebserviceQuery( config.webservice )
#sputnikId = query.getSputnikId( )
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


