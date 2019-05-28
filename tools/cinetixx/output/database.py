#!/usr/bin/python

import MySQLdb
import pytz

from console_log import eprint, safe_str

__version__ = '0.3'


class Database:
    kmysqlduplicateentry = 1062

    def __init__(self, config):
        self.config = config
        self.cur = None
        self.db = None

    def insert_auditorium( self, auditorium ):
        try:
            if auditorium['numberOfSeats'] != "":
                self.cur.execute("INSERT INTO auditorium (name, soundSystem, numberOfSeats, cinema_id, external_id) VALUES(%s, %s, %s, %s, %s)",
                        (auditorium['name'], auditorium['soundSystem'], auditorium['numberOfSeats'], 1, auditorium['id']))

            else:
                self.cur.execute("INSERT INTO auditorium (name, soundSystem, cinema_id, external_id) VALUES(%s, %s, %s, %s)",
                                 (auditorium['name'], auditorium['soundSystem'], 1, auditorium['id']))
        except MySQLdb.IntegrityError, message:
            errorcode = message[0]
            if errorcode == self.kmysqlduplicateentry:
                print ("auditorium with id " + str(auditorium['id']) + " exists, updating instead")
                self.update_auditorium(auditorium)
                # get id for external id
            else:
                raise
        else:
            row = str(self.cur.lastrowid)
            print ("auditorium with id " + row + " successfully inserted")

    def update_auditorium(self, auditorium):
        try:
            if auditorium['numberOfSeats'] != "":
                self.cur.execute("UPDATE auditorium SET name=%s, soundSystem=%s, numberOfSeats=%s WHERE external_id=%s",
                        (auditorium['name'], auditorium['soundSystem'], auditorium['numberOfSeats'], auditorium['id']))

            else:
                self.cur.execute("UPDATE auditorium SET name=%s, soundSystem=%s WHERE external_id=%s",
                        (auditorium['name'], auditorium['soundSystem'], auditorium['id']))
        except MySQLdb.Error, message:
            eprint("error: " + safe_str(message[0]))
            raise
        else:
            print ("auditorium with id " + str(auditorium['id']) + " successfully updated")

    def insert_movie(self, movie):
        genre = ", ".join(movie["genre"])
        director = ", ".join(movie["director"])
        cast = ", ".join(movie["cast"])
        try:
            self.cur.execute("INSERT INTO movies (external_id, title, duration_minutes, rating, country, " +
                    "year, genre, description, description_short, distributor, director, "
                    "cast, flag3D, flagDigital, website, producer, original_title, trailer_link) " +
                    "VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)",
                    (movie["external_id"], movie["title"], movie["duration_minutes"], movie["rating"], movie["country"],
                     movie["year"], genre, movie["description"], movie["description_short"], movie["distributor"], director,
                     cast, movie["flag3D"], movie["flagDigital"], movie.get("website"), movie.get("producer"),
                     movie.get("original_title"), movie.get("trailer")))
        except MySQLdb.IntegrityError, message:
            errorcode = message[0]
            if errorcode == self.kmysqlduplicateentry:
                print ("duplicate key error inserting movie " + str(movie["external_id"]) + ", updating instead")
                self.update_movie(movie)
            else:
                raise
        else:
            row = str(self.cur.lastrowid)
            print ("movie with id " + row + " successfully inserted " + str(movie["external_id"]))

    def update_movie(self, movie):
        genre = ", ".join(movie["genre"])
        director = ", ".join(movie["director"])
        cast = ", ".join(movie["cast"])
        try:
            self.cur.execute("UPDATE movies SET title=%s, original_title=%s, duration_minutes=%s, rating=%s, country=%s, " +
                    "year=%s, genre=%s, description=%s, description_short=%s, distributor=%s, director=%s, cast=%s, " +
                    "flag3D=%s, flagDigital=%s, website=%s, producer=%s, trailer_link=%s WHERE external_id=%s AND NOT updatable=0",
                    (movie["title"], movie.get("original_title"), movie["duration_minutes"], movie["rating"], movie["country"],
                     movie["year"], genre, movie["description"], movie["description_short"], movie["distributor"], director, cast,
                     movie["flag3D"], movie["flagDigital"], movie.get("website"), movie.get("producer"), movie.get("trailer"),
                     movie["external_id"]))
        except MySQLdb.Error, message:
            eprint("error: " + safe_str(message[0]))
            raise
        else:
            print ("movie with id " + str(movie["external_id"]) + " successfully updated")

    def insert_movie_version(self, movie):
        movie_id = self.get_id_for_movie(movie["movie_ids"][0])
        if not movie_id:
            raise Exception("parent movie id not in database")

        try:
            self.cur.execute("INSERT INTO movie_versions (movie_id, external_id, title, duration_minutes, description, description_short, " +
                    "flag3D, flagDigital, language, version, updatable) VALUES(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, 1)",
                    (movie_id, movie.get("external_id"), movie.get("title"), movie.get("duration_minutes"), movie.get("description"), movie.get("description_short"),
                     movie.get("flag3D"), movie.get("flagDigital"), movie.get("language"), movie.get("version")))
        except MySQLdb.IntegrityError, message:
            errorcode = message[0]
            if errorcode == self.kmysqlduplicateentry:
                print ("duplicate key error inserting movie " + str(movie["external_id"]) + ", updating instead")
                self.update_movie_image(movie)
            else:
                raise
        else:
            row = str(self.cur.lastrowid)
            print ("movie version with id " + row + " successfully inserted " + str(movie["external_id"]))

    def update_movie_version(self, movie):
        try:
            self.cur.execute("UPDATE movie_versions SET flag3D=%s, flagDigital=%s, duration_minutes=%s, title=%s, " +
                    "description=%s,  description_short=%s, language=%s, version=%s WHERE external_id=%s AND NOT updatable=0",
                    (movie["flag3D"], movie["flagDigital"], movie["duration_minutes"], movie["title"],
                     movie["description"], movie["description_short"], movie["language"], movie["version"], movie["external_id"]))
        except MySQLdb.Error, message:
            eprint("error: " + safe_str(message[0]))
            raise
        else:
            print ("movie version with id " + str(movie["external_id"]) + " successfully updated")

    def insert_event(self, event):
        try:
            # check for nonetype - no end may be defined
            if event["end_time"]:
                event["end_time"] = event["end_time"].astimezone (pytz.utc)
            self.cur.execute(
                "INSERT INTO `program_events` (external_id, title, start_time, end_time, duration_minutes, description, version)" +
                "VALUES(%s, %s, %s, %s, %s, %s, %s)",
                (event["external_id"], event["title"], event["start_time"].astimezone(pytz.utc), event["end_time"],
                 event["duration_minutes"], event["description"], event.get("version")))
        except MySQLdb.IntegrityError, message:
            errorcode = message[0]
            if errorcode == self.kmysqlduplicateentry:
                print ("duplicate key error inserting event " + str(event["external_id"]) + ", updating instead")
                return self.update_event(event)
            else:
                raise
        else:
            new_id = self.cur.lastrowid
            print ("event with id " + str(new_id) + " successfully inserted")
            return new_id

    def update_event(self, event):
        try:
            is_upd = 1
            self.cur.execute("SELECT updatable FROM `program_events` WHERE external_id=%s" % event["external_id"])
            row = self.cur.fetchone()
            if self.cur.rowcount > 0:
                is_upd = row[0]

            # check for nonetype - no end may be defined
            if event["end_time"]:
                event["end_time"] = event["end_time"].astimezone (pytz.utc)
            # allowed to overwrite the title'n'stuff?
            if is_upd > 0:
                self.cur.execute("UPDATE `program_events` SET title=%s, start_time=%s, end_time=%s, duration_minutes=%s, description=%s, version=%s WHERE external_id=%s",
                                 (event["title"], event["start_time"].astimezone(pytz.utc), event["end_time"],
                                  event["duration_minutes"], event["description"], event.get("version"), event["external_id"]))
            else:
                self.cur.execute("UPDATE `program_events` SET start_time=%s, end_time=%s, duration_minutes=%s WHERE external_id=%s",
                                 (event["start_time"].astimezone(pytz.utc), event["end_time"],
                                  event["duration_minutes"], event["external_id"]))
        except MySQLdb.Error, message:
            eprint("error: " + safe_str(message[0]))
            raise
        else:
            print ("event with id " + str(event["external_id"]) + " successfully updated")
            return self.get_id_for_event(event["external_id"])

    def get_id_for_event(self, external_id):
        self.cur.execute("SELECT id FROM `program_events` WHERE external_id = %s" % external_id)
        row = self.cur.fetchone()
        if self.cur.rowcount > 0:
            return row[0]
        else:
            return None

    def insert_event_movies(self, event_id, movies):
        self.cur.execute("DELETE from movies_for_event WHERE event_id=%s" % event_id)
        for movie in movies:
            if isinstance(movie, dict):
                ext_id = movie['external_id']
            else:
                ext_id = movie
            try:
                self.cur.execute("INSERT INTO movies_for_event (event_id, movie_id) VALUES (%s, (SELECT id FROM movie_versions WHERE external_id=%s))" %
                                 (event_id, ext_id))
            except MySQLdb.Error, message:
                eprint("error: adding movie %s to event %s: %s" % (str(ext_id), str(event_id), safe_str(message[0])))
            else:
                eprint("event with id %s added new movie: %s" % (str(event_id), str(ext_id)))

    def get_movie_image_id(self, image, movie_id):
        self.cur.execute("SELECT id FROM `movie_images` WHERE external_id = %s and movie_id=%s", image["external_id"], movie_id)
        row = self.cur.fetchone()
        if self.cur.rowcount > 0:
            return row[0]
        else:
            return None

    def insert_movie_image(self, image, movie_id):
        row = None
        try:
            self.cur.execute("INSERT INTO movie_images (link_url, movie_id, external_id, is_artwork, is_imported) VALUES(%s, %s, %s, %s, 1)",
                             (image["link_url"], movie_id, image["external_id"], image.get("is_artwork")))
        except MySQLdb.IntegrityError, message:
            errorcode = message[0]
            if errorcode == self.kmysqlduplicateentry:
                print ("duplicate key error inserting image " + str(image["external_id"]) + ", updating instead")
                row = self.update_movie_image(image, movie_id)
            else:
                raise
        else:
            row = str(self.cur.lastrowid)
            print ("image with id " + row + " successfully inserted")
        return row

    def update_movie_image(self, image, movie_id):
        try:
            self.cur.execute("UPDATE movie_images SET link_url=%s, movie_id=%s, is_imported=1 WHERE external_id=%s",
                             (image["link_url"], movie_id, image["external_id"]))
        except MySQLdb.Error, message:
            eprint("error: " + safe_str(message[0]))
            raise
        else:
            print ("image with id " + str(image["external_id"]) + " successfully updated")

    def get_id_for_show(self, external_id):
        self.cur.execute("SELECT id FROM shows WHERE external_id = %s" % external_id)
        row = self.cur.fetchone()
        if self.cur.rowcount > 0:
                return row[0]
        else:
            return None

    def insert_show(self, show):
        # TODO: calculate extra time -> subtract movie's duration from show's duration
        movie_id = None
        if show["movie_id"]:
            movie_id = self.get_id_for_movie_version(show["movie_id"])
        auditorium_id = self.get_id_for_auditoriumName(show["auditorium"])

        event_id = show.get("event_id")
        if event_id:
            # replace external with internal one
            event_id = self.get_id_for_event(event_id)
        try:
            self.cur.execute("INSERT INTO shows (external_id, movie_id, event_id, start_time, bookable, auditorium_id, cancelled) VALUES(%s, %s, %s, %s, %s, %s, %s)",
                             (show["external_id"], movie_id, event_id, show["start_time"].astimezone(pytz.utc),
                              show.get("bookable"), auditorium_id, 0))
        except MySQLdb.IntegrityError, message:
            errorcode = message[0]
            if errorcode == self.kmysqlduplicateentry:
                print ("duplicate key error inserting show " + str(show["external_id"]) + ", updating instead")
                self.update_show(show, movie_id, auditorium_id)
            else:
                raise
        else:
            row = str(self.cur.lastrowid)
            print ("show with id " + row + " successfully inserted")

    def update_show(self, show, movie_id=None, auditorium_id=None):
        # TODO: calculate extra time -> subtract movie's duration from show's duration
        if not movie_id and show["movie_id"]:
            movie_id = self.get_id_for_movie_version(show["movie_id"])
            if not movie_id:
                raise Exception("movie version id not in database")
        if not auditorium_id:
            auditorium_id = self.get_id_for_auditoriumName(show["auditorium"])
        if "cancelled" not in show:
            show["cancelled"] = 0

        event_id = show.get("event_id")
        if event_id:
            # replace external with internal one
            event_id = self.get_id_for_event(event_id)
        try:
            self.cur.execute("UPDATE shows SET movie_id=%s, event_id=%s, start_time=%s, auditorium_id=%s, bookable=%s, cancelled=%s WHERE external_id=%s",
                             (movie_id, event_id, show["start_time"].astimezone(pytz.utc), auditorium_id,
                              show["bookable"], show["cancelled"], show["external_id"]))
        except MySQLdb.Error, message:
            eprint("error: " + safe_str(message[0]))
            raise
        else:
            row = str(self.cur.lastrowid)
            print ("show with id " + str(show["external_id"]) + " successfully updated")

    def get_id_for_movie(self, external_id):
        self.cur.execute("SELECT id FROM movies WHERE external_id = %s" % external_id)
        row = self.cur.fetchone()
        if self.cur.rowcount > 0:
            return row[0]
        else:
            return None

    def get_movie(self, external_id):
        self.cur.execute("SELECT id, title FROM movies WHERE external_id = %s" % external_id)
        row = self.cur.fetchone()
        if self.cur.rowcount > 0:
            return dict(zip(['id', 'title'], row))
        else:
            return None

    def get_id_for_movie_version(self, external_id):
        self.cur.execute("SELECT id FROM movie_versions WHERE external_id = %s" % external_id)
        row = self.cur.fetchone()
        if self.cur.rowcount > 0:
            return row[0]
        else:
            return None

    def get_id_for_auditoriumName(self, name):
        self.cur.execute("SELECT id FROM auditorium WHERE name = '%s'" % name)
        row = self.cur.fetchone()
        if self.cur.rowcount > 0:
            return row[0]
        else:
            return None

    def get_movie_version_for_movie(self, external_id):
        self.cur.execute("SELECT mv.id, mv.language, mv.version FROM movie_versions mv JOIN movie m ON m.id=mv.movie_id WHERE m.external_id = %s" % external_id)
        rows = self.cur.fetchall()
        if self.cur.rowcount > 0:
            return rows
        else:
            return None

    def get_all_current_shows(self):
        self.cur.execute("SELECT external_id, start_time, movie_id, event_id, cancelled FROM shows WHERE start_time>current_timestamp ORDER BY start_time ASC")
        result = []
        utc_tz = pytz.utc
        row = self.cur.fetchone()
        while row:
            show = {
                'external_id': row[0],
                'start_time': row[1],
                'movie_id': row[2],
                'event_id': row[3],
                'cancelled': row[4]
            }
            # now add timezone info - mysql has none, but we save everything in utc
            show['start_time'] = utc_tz.localize(show['start_time'], is_dst=None)
            result.append(show)
            row = self.cur.fetchone()
        return result

    def cancel_show(self, extid):
        self.cur.execute("UPDATE shows set cancelled=1 WHERE external_id=%s" % extid)
        return

    def open(self):
        self.db = MySQLdb.connect(host=self.config['host'], user=self.config['user'], passwd=self.config['password'],
                                  db=self.config['database'], charset='utf8')
        self.db.autocommit(True)
        self.cur = self.db.cursor()

    def close(self):
        self.cur.close()
        self.db.close()

    def is_open(self):
        return self.cur is not None
