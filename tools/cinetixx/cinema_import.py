#!/usr/bin/python
# -*- coding: utf-8 -*-

import datetime
import argparse
import logging
import config
import json
import sys

import console_log
from cinetixx.importer import CinetixxImport
from output.database import Database

__version__ = '1.0'


class Main:

    SHORT_DESCR_LENGTH = 500

    def __init__(self, classargs):
        if classargs.config_file:
            # print 'use config file: ' + str(args.config_file[0])
            self.load_config(classargs.config_file[0])

        self.importer = CinetixxImport(config.webservice)
        self.output = Database(config.db)
        self.sputnikId = self.importer.get_cinema_id()

    def insert_all_auditoriums(self):
        was_open = True
        if not self.output.is_open():
            self.output.open()
            was_open = False

        auditorium_list = self.importer.get_cinema_data(self.sputnikId)
        for auditorium in auditorium_list:
            self.output.insert_auditorium(auditorium)

        if not was_open:
            self.output.close()

    def insert_program(self, start_date, no_days):
        was_open = True
        if not self.output.is_open():
            self.output.open()
            was_open = False

        # get all events for given period
        result = self.importer.get_program_for_period(start_date, no_days)
        # get details for each sub list
        # first  - movie base information
        for movie in result['movies']:
            if movie['description_short'] and len(movie['description_short']) > Main.SHORT_DESCR_LENGTH:
                movie['description_short'] = movie['description_short'][0:Main.SHORT_DESCR_LENGTH-3] + '...'

            try:
                movie_id = self.output.get_id_for_movie(movie['external_id'])
                if movie_id:
                    # this one exists, try to update
                    self.output.update_movie(movie)
                else:
                    movie_id = self.output.insert_movie(movie)
                for image in movie["Images"]:
                    if movie_id:
                        try:
                            self.output.insert_movie_image(image, movie_id)
                        except:
                            console_log.eprint("Error inserting image for movie with internal id %s: %s %s" % (
                                movie_id, sys.exc_info()[0], sys.exc_info()[1]))
            except:
                console_log.eprint("Error inserting movie %s: %s %s" % (
                    movie['external_id'], sys.exc_info()[0], sys.exc_info()[1]))

        # second - movie_versions
        for mv in result['movie_versions']:
            # fix - inconsistent cinetixx data
            #  - short description to long
            if mv['description_short'] and len(mv['description_short']) > Main.SHORT_DESCR_LENGTH:
                mv['description_short'] = mv['description_short'][0:Main.SHORT_DESCR_LENGTH-3] + '...'
            mv_id = "<unset>"
            try:
                mv_id = self.output.get_id_for_movie_version(mv['external_id'])
                if mv_id:
                    # this one exists, try to update
                    self.output.update_movie_version(mv)
                else:
                    mv_id = self.output.insert_movie_version(mv)
            except:
                console_log.eprint("Error inserting movie version %s (external %s): %s %s" % (
                    mv_id, mv['external_id'], sys.exc_info()[0], sys.exc_info()[1]))

        # now all events
        for ev in result['events']:
            try:
                ev_id = self.output.get_id_for_event(ev['external_id'])
                if ev_id:
                    # this one exists, try to update
                    self.output.update_event(ev)
                else:
                    ev_id = self.output.insert_event(ev)
                # add all sub-movies to cross table - this may contain movie_ids and no movie_version_ids!
                # create versions as needed
                if 'movie_version_ids' not in ev:
                    ev['movie_version_ids'] = []
                if 'movie_ids' in ev:
                    for mid in ev['movie_ids']:
                        # already created before?
                        old_mv = self.output.get_id_for_movie_version(mid)
                        if old_mv:
                            ev['movie_version_ids'].append(mid)
                            continue

                        version_list = self.output.get_movie_version_for_movie(mid)
                        if version_list:
                            # check all versions for best fit
                            item_found = False
                            for item in version_list:
                                if item[2] == ev.get('version'):
                                    item_found = True
                                    ev['movie_version_ids'].append(item[0])
                                    break
                            if not item_found:
                                self.create_movie_version_from_event(ev, mid)
                                ev['movie_version_ids'].append(mid)
                        else:
                            # create new from event data
                            self.create_movie_version_from_event(ev, mid)
                            ev['movie_version_ids'].append(mid)

                self.output.insert_event_movies(ev_id, ev['movie_version_ids'])
            except:
                console_log.eprint("Error getting event %s: %s %s" % (
                    ev['external_id'], sys.exc_info()[0], sys.exc_info()[1]))

        # last: shows referencing them all
        # need to check for deleted shows as this is not available from import
        current_shows = self.output.get_all_current_shows()

        for show in result['shows']:
            try:
                show_id = self.output.get_id_for_show(show['external_id'])
                if show_id:
                    # this one exists, try to update
                    self.output.update_show(show)
                    # and remove from current
                    for c_show in current_shows:
                        if show['external_id'] == c_show['external_id']:
                            current_shows.remove(c_show)
                            break
                else:
                    show_id = self.output.insert_show(show)
            except:
                exc_info = sys.exc_info()
                msg = str(exc_info[0]) + str('' if len(exc_info) < 2 else exc_info[1])
                console_log.eprint("Error getting show %s: %s" % (show['external_id'], msg))

        # all shows in current list have no new version / must be cancelled
        for show in current_shows:
            try:
                self.output.cancel_show(show['external_id'])
            except:
                exc_info = sys.exc_info()
                msg = str(exc_info[0]) + str('' if len(exc_info) < 2 else exc_info[1])
                console_log.eprint("Error cancelling show %s: %s" % (show['external_id'], msg))

        if not was_open:
            self.output.close()

    def insert_all(self, start_date, no_days):
        self.output.open()
        self.insert_all_auditoriums()
        self.insert_program(start_date, no_days)
        self.output.close()

    @staticmethod
    def load_config(config_file):
        json_data = json.load(config_file)
        if json_data.get('db'):
            for key in json_data.get('db'):
                config.db[key] = json_data['db'][key]
        if json_data.get('movie_import'):
            for key in json_data.get('movie_import'):
                config.webservice[key] = json_data['movie_import'][key]

    def create_movie_version_from_event(self, ev, mid):
        movie = self.output.get_movie(mid)
        if not movie:
            console_log.eprint(
                "movie not found for movie_id %s, event_id %s - %s" % (mid, ev['external_id'], ev['title']))
            return None
        new_mv = {
            'external_id': mid,
            'movie_ids': [mid],
            'language': ev.get('language'),
            'version': ev.get('version'),
            'title': movie.get('title')
        }
        self.output.insert_movie_version(new_mv)
        return new_mv


logging.basicConfig(level=logging.WARN)
logging.getLogger('suds.client').setLevel(logging.CRITICAL)

parser = argparse.ArgumentParser(
    description='query cinetixx webservice and import new program data into local database.')
parser.add_argument('-c', '--config', dest='config_file',
                    nargs=1, type=argparse.FileType('r'),
                    help='json config file for connection data (default config.py)')
parser.add_argument('-d', '--days', dest='day_count',
                    type=int,
                    help='number of days into future to import (default from config file)')

# let params overwrite it
try:
    args = parser.parse_args()
    startDate = datetime.datetime.now()
    main = Main(args)
    days = args.day_count or config.webservice["import_days"]  # exception if booth not set

    # print 'using no days: ', days
    # now start import
    # startDate = startDate + datetime.timedelta( days=2 )
    print("%s import started" % str(datetime.datetime.now()))
    main.insert_program(startDate, days)
    print("%s import finished" % str(datetime.datetime.now()))
except Exception as e:
    console_log.eprint("Exec Error({0}): {1}".format(
        e.errno if hasattr(e, 'errno') else 0,
        console_log.safe_str(e.message) if hasattr(e, 'message') and e.message else console_log.safe_str(e)))

sys.exit(console_log.exit_error_code)
