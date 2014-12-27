#!/usr/bin/python
from suds.client import Client
from suds.sax.element import Element
from suds.sax.attribute import Attribute
import MySQLdb
import datetime 

class WebserviceQuery:
	def __init__( self, config,  ):
		url = config['url']
		self.client = Client( url )
		login = Element( 'Login' ).setText( config['username'] )
		pwd = Element( 'Password' ).setText( config['password'] )
		reqsoapheader = Element( 'AuthenticationSoapHeader' )
		reqsoapheader.children = [login, pwd]
		reqsoap_attribute = Attribute( 'xmlns', config['namespace'] )
		reqsoapheader.append(reqsoap_attribute)
		self.client.set_options(soapheaders=reqsoapheader)
		self.cinema_name = config['cinema-city']
		self.cinema_city = config['cinema-name'] 
		
	def getSputnikId( self ):
		result = self.client.service.GetMandatorCinemas( )
		sputnikId = 1237468276
		for cinema in result.Cinemas.DTOCinemaExtended:
			if cinema.Name == self.cinema_name and cinema.City == self.cinema_city:
				sputnikId = cinema._CinemaId	
		return sputnikId

	def auditoriumsForCinema( self, sputnikId ):
		auditoriums = [ ]
		result = self.client.service.GetAuditoriumsForCinema( cinemaId=sputnikId )
		for auditorium in result.AuditoriumInformationList.DTOAuditoriumInformation:
			auditoriums.append(auditorium._AuditoriumId)
		return auditoriums
			
	def auditoriumInformation( self, auditorium ):
		result = self.client.service.GetAuditoriumInformation( auditoriumId=auditorium )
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
				try:
					if person.CastTypeKey == "DIR":
						movie["director"].append(person.FirstName.strip())
					elif person.CastTypeKey == "ACT":
						movie["cast"].append(person.FirstName.strip())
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
		
		if hasattr( result, 'LinkMovieInfo' ):
			movie["website"] = result.LinkMovieInfo
		else:
			movie["website"] = ""
		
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
		movieIds = eventInfo.MovieIds[0]
		movies = [ ]
		for mid in movieIds:
			movie = self.getMovieInformation( mid )
			movies.append( movie )
		return movies
	
	# tested ok	
	def getMoviesForPeriod( self, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		result = self.client.service.GetEventsForCinema( cinemaId=self.getSputnikId( ), dateFrom=startDate, dateUntil=endDate )
				
		events = [ ]	
		
		if result.Events != "":	
			for event in result.Events.DTOEventShort:
				events.append( event._EventId )
		return events		

	# tested ok
	def getShowsForEvent( self, event, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		result = self.client.service.GetShowsForEvent( eventId=event, dateFrom=startDate, dateUntil=endDate )
		shows = [ ]
		
		if result.Shows != "":	
			for show in result.Shows:
				shows.append( (show[1])[0]._ShowId )
		return shows

	# tested ok
	def getAllShows( self, sputnik, startDate, noDays ):
		endDate = startDate + datetime.timedelta( days=noDays )
		result = self.client.service.GetShowsForCinema( cinemaId=sputnik, dateFrom=startDate, dateUntil=endDate )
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

				# call self.client.service.GetShowInformation( showId=show["external_id"] ) for extra information

				shows.append( show )
		return shows

	# tested ok
	def getEventDetails( self, eventId ):
		result = self.client.service.GetEventInformation( eventId=eventId )
		event = { }
		event["external_id"] = result._EventId
 		event["title"] = result.Name
		event["startTime"] = result.DateFrom
		event["durationMinutes"] = result.Duration
		return event
	
# Testing Section
#query = WebserviceQuery( )
#sputnikId = query.getSputnikId( )
#query.getAllAuditoriums( cinemaId=sputnikId )

#startDate = datetime.datetime.now( ) + datetime.timedelta( days=-7 )
#query.getMoviesForPeriod( startDate, 7 )

#event=1245102673
#query.getMovieInformation( event )
#query.getShowsForEvent( event, startDate, 3 )
# query.getAllShows( sputnikId, startDate, 7)




