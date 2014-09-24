#!/usr/bin/python
from webservicequery import WebserviceQuery
from database import Database
import datetime 
import sys

query = WebserviceQuery( )
sputnikId = query.getSputnikId( )

class Main:

	# tested ok
	def insertAllAuditoriums( self, database ):
		auditoriumList = query.getAllAuditoriums( cinemaId=sputnikId )
		for auditorium in auditoriumList:
			database.insertAuditorium( auditorium )

	# tested ok
	def insertAllShows( self, database, startDate, noDays ):
		shows = query.getAllShows( sputnikId, startDate, noDays )
		for show in shows:
			database.insertShow( show )

	# tested ok
	def insertAllMovies( self, database, startDate, noDays ):
		# get all events for given period
		events = query.getMoviesForPeriod( startDate, noDays )
		# get details for each
		for event in events:
			movies = query.getMovies( event )
			
			for movie in movies:
				# insert movie details in movie table
				database.insertMovie( movie )

				# insert images in image table
				first = True
				for image in movie["Images"]:
					movieId = database.getMovieIdForExternalId( movie["external_id"] )
					if( first ):
						first = False
						database.insertImage( image, movieId, True )
					else: 
						database.insertImage( image, movieId, False )

			# if entry has more than one movie then it is an event of some sort
			if len( movies ) > 1:
				eventDetails = query.getEventDetails( event )
				database.insertEvent( eventDetails )

	# tested ok
	def insertAll( self, startDate, noDays ):
		database = Database( )
		self.insertAllAuditoriums( database )
		self.insertAllMovies( database, startDate, noDays )
		self.insertAllShows( database, startDate, noDays )
		database.close( )
				
# TEST CALLS
main = Main( )
startDate = datetime.datetime.now( )
days = 10
if len( sys.argv ) > 1:
	days = int( sys.argv[1] )
main.insertAll( startDate, days )
