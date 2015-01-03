#!/usr/bin/python
import MySQLdb

class Database:
	kmysqlduplicateentry = 1062

	def __init__( self, config ):
		self.db = MySQLdb.connect( config['host'], config['user'], config['password'], config['database'] )
		self.db.autocommit( True )
		self.cur = self.db.cursor( ) 
		
	# tested ok
	def insertAuditorium( self, auditorium ):
		try: 
			if auditorium['numberOfSeats'] != "":
				self.cur.execute( "INSERT INTO auditorium (name, soundSystem, numberOfSeats, cinema_id, external_id) VALUES(%s, %s, %s, %s, %s)", ( auditorium['name'], auditorium['soundSystem'], auditorium['numberOfSeats'], 1, auditorium['id'] ))
			
			else:
				self.cur.execute( "INSERT INTO auditorium (name, soundSystem, cinema_id, external_id) VALUES(%s, %s, %s, %s)", ( auditorium['name'], auditorium['soundSystem'], 1, auditorium['id'] ) )
		except MySQLdb.IntegrityError, message:
			errorcode = message[0] 
			if errorcode == self.kmysqlduplicateentry:
				print ( "auditorium with id " +  str( auditorium['id'] ) + " exists, updating instead" )
				self.updateAuditorium( auditorium )
				# get id for external id
			else:
				raise
		else:
			row = str( self.cur.lastrowid )
			print ( "auditorium with id " + row + " successfully inserted" )

	# tested ok
	def updateAuditorium( self, auditorium ):
		try: 
			if auditorium['numberOfSeats'] != "":
				self.cur.execute( "UPDATE auditorium SET name=%s, soundSystem=%s, numberOfSeats=%s WHERE external_id=%s", ( auditorium['name'], auditorium['soundSystem'], auditorium['numberOfSeats'], auditorium['id'] ))
			
			else:
				self.cur.execute( "UPDATE auditorium SET name=%s, soundSystem=%s WHERE external_id=%s", ( auditorium['name'], auditorium['soundSystem'], auditorium['id'] ) )
		except MySQLdb.Error, message:
			print "error: " + str( message[0] )
			raise 
		else:
			print ( "auditorium with id " + str( auditorium['id'] ) + " successfully updated" )

	# tested ok	
	def insertMovie( self, movie ):
		genre = ",".join( movie["genre"] )
		director = ",".join( movie["director"] )
		cast = ",".join( movie["cast"] )
		try:
			self.cur.execute( "INSERT INTO movie (external_id, title, durationMinutes, rating, country, year, genre, descriptionLong, distributor, director, cast, flag3D, flagDigital, website) VALUES(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)", ( movie["external_id"], movie["title"], movie["durationMinutes"], movie["rating"], movie["country"], movie["year"], genre, movie["descriptionLong"], movie["distributor"], director, cast, movie["flag3D"], movie["flagDigital"], movie["website"] ))
		except MySQLdb.IntegrityError, message:
			errorcode = message[0] 
			if errorcode == self.kmysqlduplicateentry:
				print ( "duplicate key error inserting movie " + str( movie["external_id"] ) + ", updating instead" )
				self.updateMovie( movie )
			else:
				raise
		else:
			row = str( self.cur.lastrowid )
			print ( "movie with id " + row + " successfully inserted " + str( movie["external_id"] ))

	# tested ok
	def updateMovie( self, movie ):
		genre = ", ".join( movie["genre"] )
		director = ", ".join( movie["director"] )
		cast = ", ".join( movie["cast"] )
		try:
			self.cur.execute( "UPDATE movie SET title=%s, durationMinutes=%s, rating=%s, country=%s, year=%s, genre=%s, descriptionLong=%s, distributor=%s, director=%s, cast=%s, flag3D=%s, flagDigital=%s, website=%s WHERE external_id=%s AND NOT updatable=0", ( movie["title"], movie["durationMinutes"], movie["rating"], movie["country"], movie["year"], genre, movie["descriptionLong"], movie["distributor"], director, cast, movie["flag3D"], movie["flagDigital"], movie["website"], movie["external_id"]))
		except MySQLdb.Error, message:
			print "error: " + str( message[0] )
			raise 
		else:
			print ( "movie with id " + str( movie["external_id"] ) + " successfully updated" )

	# tested ok
	def insertEvent( self, event ):
		try:
			self.cur.execute( 
				"INSERT INTO `event` (external_id, title, startTime, endTime, durationMinutes, description) VALUES(%s, %s, %s, %s, %s, %s)", 
				( event["external_id"], event["title"], event["startTime"], event["endTime"], event["durationMinutes"],
				  event["description"] ))
		except MySQLdb.IntegrityError, message:
			errorcode = message[0] 
			if errorcode == self.kmysqlduplicateentry:
				print ("duplicate key error inserting event " + str(event["external_id"]) + ", updating instead")
				return self.updateEvent( event )
			else:
				raise
		else:
			new_id = self.cur.lastrowid
			print ("event with id " + str(new_id) + " successfully inserted")
			return new_id

	# not tested, lack of data
	def updateEvent( self, event ):
		try:
			is_upd = 1
			self.cur.execute( "SELECT updatable FROM `event` WHERE external_id=%s", event["external_id"])
			row = self.cur.fetchone()
			if self.cur.rowcount > 0:
				is_upd = row[0]
			
			# allowed to overwrite the title'n'stuff?
			if is_upd > 0:
				self.cur.execute( "UPDATE `event` SET title=%s, startTime=%s, endTime=%s, durationMinutes=%s, description=%s WHERE external_id=%s", 
							( event["title"], event["startTime"], event["endTime"], event["durationMinutes"], event["description"],
							event["external_id"] ))
			else:
				self.cur.execute( "UPDATE `event` SET startTime=%s, endTime=%s, durationMinutes=%s WHERE external_id=%s", 
							( event["startTime"], event["endTime"], event["durationMinutes"], event["external_id"] ))
		except MySQLdb.Error, message:
			print "error: " + str(message[0])
			raise 
		else:
			print ("event with id " + str(event["external_id"]) + " successfully updated")
			return self.getEventId( event["external_id"] )
	
	def getEventId( self, external_id ):
		self.cur.execute( "SELECT id FROM `event` WHERE external_id = %s", external_id )
		row = self.cur.fetchone()
		if self.cur.rowcount > 0:
			return row[0]
		else:
			return None
		
	def insertEventMovies(self, event_id, movies):
		self.cur.execute("DELETE from movies_for_event WHERE event_id=%s", (event_id));
		for movie in movies:
			try:
				self.cur.execute( "INSERT INTO movies_for_event (event_id, movie_id) VALUES (%s, (SELECT id FROM movie WHERE external_id=%s))",
								 (event_id, movie['external_id']))
			except MySQLdb.Error, message:
				print "error: adding movie %s to event %s: %s" % (str(movie['external_id']), str(event_id), str(message[0]))
			else:
				print "event with id %s added new movie: %s" % (str(event_id), str(movie['external_id']))

			
	# tested ok
	def insertImage( self, image, movieId, isLogo ):
		try:
			if( isLogo ):
				self.cur.execute( "INSERT INTO image (linkUrl, movie_id, external_id, isLogo) VALUES(%s, %s, %s, %s)", ( image["link"], movieId, image["external_id"], 1 ) )
			else:
				self.cur.execute( "INSERT INTO image (linkUrl, movie_id, external_id) VALUES(%s, %s, %s)", ( image["link"], movieId, image["external_id"] ) )
		except MySQLdb.IntegrityError, message:
			errorcode = message[0] 
			if errorcode == self.kmysqlduplicateentry:
				print ( "duplicate key error inserting image "  + str( image["external_id"] ) + ", updating instead" )
				self.updateImage( image, movieId )
			else:
				raise
		else:
			row = str(self.cur.lastrowid)
			print ("image with id " + row + " successfully inserted")
	
	# tested ok
	def updateImage( self, image, movieId ):
		try:
			self.cur.execute( "UPDATE image SET linkUrl=%s, movie_id=%s WHERE external_id=%s", ( image["link"], movieId, image["external_id"] ) )
		except MySQLdb.Error, message:
			print "error: " + str( message[0] )
			raise 
		else:
			row = str( self.cur.lastrowid )
			print ( "image with id " + str( image["external_id"] ) + " successfully updated" )

	# tested ok
	def insertShow( self, show ):
		# TODO: calculate extra time -> subtract movie's duration from show's duration
		movieId = self.getMovieIdForExternalId( show["movie"] )
		# if movieId == None call query.getMovieInformation once again and save movie in db
		if movieId is None:
			raise Exception( "movie id not in database" )
		auditoriumId = self.getAuditoriumIdForAuditoriumName( show["auditorium"] )
		try:
			self.cur.execute( "INSERT INTO sputnik.show (external_id, movie_id, event_id, startTime, auditorium_id, version ) VALUES(%s, %s, %s, %s, %s, %s)", 
							( show["external_id"], movieId, show.get("event_id"), show["startTime"], auditoriumId, show["version"] ) )
		except MySQLdb.IntegrityError, message:
			errorcode = message[0] 
			if errorcode == self.kmysqlduplicateentry:
				print ( "duplicate key error inserting show " + str( show["external_id"] ) + ", updating instead" )
				self.updateShow( show, movieId, auditoriumId )
			else:
				raise 
		else:
			row = str( self.cur.lastrowid )
			print ( "show with id " + row + " successfully inserted" )

	# tested ok
	def updateShow( self, show, movieId, auditoriumId ):
		# TODO: calculate extra time -> subtract movie's duration from show's duration
		try:
			self.cur.execute( "UPDATE sputnik.show SET movie_id=%s, event_id=%s, startTime=%s, auditorium_id=%s, version=%s WHERE external_id=%s", 
							( movieId, show.get("event_id"), show["startTime"], auditoriumId, show["version"], show["external_id"] ) )
		except MySQLdb.Error, message:
			print "error: " + str( message[0] )
			raise 
		else:
			row = str( self.cur.lastrowid )
			print ( "show with id " + str( show["external_id"] ) + " successfully updated" )

	# tested ok
	def getMovieIdForExternalId( self, externalId ):
		self.cur.execute( "SELECT id FROM movie WHERE external_id = %s", externalId )
	    	row = self.cur.fetchone()
		if self.cur.rowcount > 0:
	    		return row[0]
		else:
			return None

	# tested ok
	def getAuditoriumIdForAuditoriumName( self, name ):
		self.cur.execute( "SELECT id FROM auditorium WHERE name = %s", name )
	    	row = self.cur.fetchone()
	    	if self.cur.rowcount > 0:
	    		return row[0]
		else:
			return None
	
	def close( self ):
		self.cur.close( )
		self.db.close( )
		


