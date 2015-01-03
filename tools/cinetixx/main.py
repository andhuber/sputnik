#!/usr/bin/python
from webservicequery import WebserviceQuery
from database import Database
import datetime 
import argparse
import config
import json
import sys


class Main:

	# tested ok
	def insertAllAuditoriums( self, database ):
		auditoriumList = importer.getAllAuditoriums( cinemaId=sputnikId )
		for auditorium in auditoriumList:
			database.insertAuditorium( auditorium )

	# tested ok
	def insertAllShows( self, database, startDate, noDays ):
		shows = importer.getAllShows( sputnikId, startDate, noDays )
		for show in shows:
			# check if event id is needed or not
			if show.get('event'):
				show['event_id'] = database.getEventId( show['event'] )
			database.insertShow( show )

	# tested ok
	def insertAllMovies( self, database, startDate, noDays ):
		# get all events for given period
		events = importer.getMoviesForPeriod( startDate, noDays )
		# get details for each
		for event in events:
			movies = importer.getMovies( event )
			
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
				eventDetails = importer.getEventDetails( event )
				ev_id = database.insertEvent( eventDetails )
				database.insertEventMovies(ev_id, movies)

	# tested ok
	def insertAll( self, startDate, noDays ):
		database = Database(config.db)
		self.insertAllAuditoriums( database )
		self.insertAllMovies( database, startDate, noDays )
		self.insertAllShows( database, startDate, noDays )
		database.close( )

	def load_config(self, config_file):
		#print '** old config:' 
		#print config.db
		#print config.webservice
		json_data = json.load(config_file)
		#print '** json file read:'
		#print json_data
		if json_data.get('db'):
			for key in json_data.get('db'):
				config.db[key] = json_data['db'][key]
		if json_data.get('movie-import'):
			for key in json_data.get('movie-import'):
				config.webservice[key] = json_data['movie-import'][key]
		#print '** new config:' 
		#print config.db
		#print config.webservice
		
				
# TEST CALLS

parser = argparse.ArgumentParser(
	description='query cinetixx webservice and import new program data into local database.')
parser.add_argument('-c', '--config', dest='config_file',
                   nargs=1, type=argparse.FileType('r'),
                   help='json config file for connecion data (default config.py)')
parser.add_argument('daycount', type=int, default=10,
                   help='number of days into future to import (default 10)')

main = Main()
# let params overwrite it
args = parser.parse_args()
if args.config_file:
	#print 'use config file: ' + str(args.config_file[0])
	main.load_config(args.config_file[0])
	
importer = WebserviceQuery(config.webservice)
sputnikId = importer.getSputnikId( )
startDate = datetime.datetime.now( )
days = args.daycount
#print 'using no days: ', days

# now start import
#startDate = startDate + datetime.timedelta( days=10 )
main.insertAll( startDate, days )
