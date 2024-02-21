#!/usr/bin/python
import datetime
import sys

from cinetixx.wsquery import WebserviceQuery
from console_log import eprint

__version__ = '0.3'


class CinetixxImport:
    def __init__(self, config):
        self.config = config
        self.debug = config.get('debug')
        self.webservice = WebserviceQuery(config)

    def get_cinema_id(self):
        return self.webservice.get_cinema_id()

    def get_cinema_data(self, cinema_id):
        return self.webservice.get_all_auditoriums(cinema_id)

    def get_program_for_period(self, start_date, no_days):
        ret = {
            "shows": self.webservice.get_shows_for_period(start_date, no_days)
        }
        print("%s got shows from webservice: %s" % (str(datetime.datetime.now()), len(ret["shows"])))

        movie_versions = {}
        movies = {}
        events = {}

        # first - get unique list of movie_versions from the show list
        # we cannot check show[movie_id] as it does not contain all movie_ids from events with multiple movies
        # fix it now
        for show in ret["shows"]:
            try:
                mv_id = show["event"]
                show["movie_id"] = mv_id
                if mv_id not in movie_versions:
                    movie_info = self.webservice.get_movie_version(mv_id)
                    if movie_info:
                        movie_versions[mv_id] = movie_info
            except:
                exc_info = sys.exc_info()
                msg = str(exc_info[0]) + str('' if len(exc_info) < 2 else exc_info[1])
                eprint("Error getting movie version for show %s: %s" % (show["id"], msg))

        print("%s got different movie_versions from webservice: %s" % (str(datetime.datetime.now()), len(movie_versions)))

        # now get unique list of referenced movies from our movie_versions
        # and check if a movie_version is an event instead (=contains many movies)
        add_to_versions_list = []
        for mv in movie_versions.values():
            # python cannot delete while in for loop
            # copy the elements and remove afterwards (as most of the time nothing is to delete...)
            del_list = []
            id_list = mv["movie_ids"]
            for mid in id_list:
                if mid not in movies:
                    try:
                        movie_data = self.webservice.get_movie_information(mid)
                        if not (movie_data.get('title') == 'DUMMY' and movie_data.get('country') == ''):
                            movies[mid] = movie_data
                        else:
                            del_list.append(mid)
                    except:
                        exc_info = sys.exc_info()
                        msg = str(exc_info[0]) + str('' if len(exc_info) < 2 else exc_info[1])
                        eprint("Error getting movie version for movie %s: %s" % (mid, msg))
            for i in del_list:
                mv["movie_ids"].remove(i)

            # now check for event
            if len(id_list) == 0 or len(id_list) > 1:
                events[mv["external_id"]] = mv

        print("%s got different movies from webservice: %s" % (str(datetime.datetime.now()), len(movie_versions)))

        # fix lists - replace movie_version with the event if needed
        for show in ret["shows"]:
            if show["event"] in events:
                show["event_id"] = show["event"]
                if show["movie_id"] in movie_versions:
                    del movie_versions[show["movie_id"]]
                show["movie_id"] = None

        # now create final structure with 'shows', 'movie_versions', 'movies' and 'events'
        ret["movie_versions"] = movie_versions.values()
        ret["movies"] = movies.values()
        ret["events"] = events.values()

        dtnow = str(datetime.datetime.now())
        print("%s events created from movie versions: %s" % (dtnow, str(len(ret["events"]))))
        print("%s webservice queries finished" % dtnow)

        return ret
