# -*- coding: utf-8 -*-

from datetime import datetime, timedelta
from pytz import timezone
import re

from suds.client import Client
from suds.sax.element import Element
from suds.sax.attribute import Attribute

from console_log import eprint, safe_str

__author__ = 'stefan'
__version__ = '0.4'


class WebserviceQuery:
    def __init__(self, config):
        """ webservice configuration with dict and the following keys:
            * url - webservice base url
            * login - username for webservice
            * password - password for webservice
            * namespace - soap xml namespace for queries
            * cinema_name - name of the cinema to import data from as known at the cinetixx webservice
            * cinema_city - city of the cinema as set in cinetixx
            * debug - (optional) true to write query results to files
        """
        url = config['url']
        self.client = Client(url)
        login = Element('Login').setText(config['username'])
        pwd = Element('Password').setText(config['password'])
        reqsoap_header = Element('AuthenticationSoapHeader')
        reqsoap_header.children = [login, pwd]
        reqsoap_attribute = Attribute('xmlns', config['namespace'])
        reqsoap_header.append(reqsoap_attribute)
        self.client.set_options(soapheaders=reqsoap_header)
        self.cinema_name = config['cinema_name']
        self.cinema_city = config['cinema_city']
        self.sputnikId = None
        self.debug = config.get('debug')
        if not config.get('timezone'):
            config['timezone'] = 'Europe/Berlin'
        self.default_timezone = timezone(config['timezone'])

    def get_cinema_id(self):
        """ find the needed cinema id for the configured cinema to query program and events.
        """
        if self.sputnikId is None:
            result = self.client.service.GetMandatorCinemas()
            self.dump_xml_to_file('GetMandatorCinemas.txt', result)
            for cinema in result.Cinemas.DTOCinemaExtended:
                if 'City' in cinema and cinema.City == self.cinema_city:
                    if self.cinema_name in cinema.Name:
                        self.sputnikId = cinema._CinemaId
                        break
        return self.sputnikId

    def auditoriums_for_cinema(self, cinema_id):
        """ get a list with all auditoriums and their information for a given cinema.
            The id can be got from the method getCinemaId().
        """
        auditoriums = []
        result = self.client.service.GetAuditoriumsForCinema(cinemaId=cinema_id)
        self.dump_xml_to_file('GetAuditoriumsForCinema_' + str(cinema_id) + '.txt', result)
        for auditorium in result.AuditoriumInformationList.DTOAuditoriumInformation:
            auditoriums.append(auditorium._AuditoriumId)
        return auditoriums

    def auditorium_information(self, auditorium):
        """ get all information for a given auditorium id
        """
        result = self.client.service.GetAuditoriumInformation(auditoriumId=auditorium)
        self.dump_xml_to_file('GetAuditoriumInformation_' + str(auditorium) + '.txt', result)
        auditorium_information = {
            "id": result._AuditoriumId,
            "name": result.Name
        }
        if result.SeatConfigurationList != "":
            auditorium_information["numberOfSeats"] = len(result.SeatConfigurationList.keys())
        else:
            auditorium_information["numberOfSeats"] = 0
        if "SoundSystem" in result:
            auditorium_information["soundSystem"] = result.SoundSystem
        else:
            auditorium_information["soundSystem"] = ""

        return auditorium_information

    def get_all_auditoriums(self, cinema_id):
        """ get a list with all auditoriums for a cinema with all information from these
            auditoriums.
            This method calls auditoriums_for_cinema() and auditorium_information()
        """
        auditoriums = self.auditoriums_for_cinema(cinema_id)
        auditorium_info = []
        for auditorium in auditoriums:
            auditorium_info.append(self.auditorium_information(auditorium))
        return auditorium_info

    def get_movie_information(self, mid):
        """ this method calls the ws method GetMovieInformation for a given movie id
        """
        result = self.client.service.GetMovieInformation(movieId=mid)
        self.dump_xml_to_file('GetMovieInformation' + str(mid) + '.txt', result)
        if not result:
            raise ValueError('NO RESULT FOR movieId ON GetMovieInformation : ' + str(mid))

        movie = {
            "external_id": result._MovieId
        }
        dtor_movie = result.MovieDetails.DTORMovie[0]

        # sometimes the movie does not have the attributes, sometimes they exist but are None
        if hasattr(dtor_movie, 'Name') and dtor_movie.Name:
            movie["title"] = dtor_movie.Name.strip()
        else:
            movie["title"] = ""

        if hasattr(dtor_movie, 'OriginalName') and dtor_movie.OriginalName:
            movie["original_title"] = dtor_movie.OriginalName.strip()
        else:
            movie["original_title"] = ""

        if hasattr(result, 'Duration'):
            movie["duration_minutes"] = result.Duration
        else:
            movie["duration_minutes"] = ""

        if hasattr(dtor_movie, 'Rating') and dtor_movie.Rating:
            movie["rating"] = dtor_movie.Rating.strip()
        else:
            movie["rating"] = ""

        if hasattr(dtor_movie, 'Country') and dtor_movie.Country:
            movie["country"] = dtor_movie.Country.strip()
        else:
            movie["country"] = ""

        if hasattr(dtor_movie, 'Year'):
            movie["year"] = dtor_movie.Year
        else:
            movie["year"] = None

        movie["genre"] = []

        if hasattr(dtor_movie, 'Genre') and len(dtor_movie.Genre) > 0:
            for genre in dtor_movie.Genre[0]:
                movie["genre"].append(genre.strip())

        # movie["producer"] = ?
        if hasattr(dtor_movie, 'Distributor') and dtor_movie.Distributor:
            movie["distributor"] = dtor_movie.Distributor.strip()
        else:
            movie["distributor"] = ""

        movie["director"] = []
        movie["cast"] = []
        if hasattr(dtor_movie, 'CastList') and len(dtor_movie.CastList) > 0:
            for person in dtor_movie.CastList[0]:
                # strange at cinetixx - sometimes object without FirstName attribute?!?
                # sometimes Name + FirstName ...
                try:
                    person_name = None
                    if hasattr(person, 'FirstName'):
                        person_name = person.FirstName.strip()
                    if hasattr(person, 'Name'):
                        if person_name:
                            person_name += " " + person.Name.strip()
                        else:
                            person_name = person.Name.strip()

                    if person_name:
                        if person.CastTypeKey == 'DIR':
                            movie["director"].append(person_name)
                        elif person.CastTypeKey == 'ACT':
                            movie["cast"].append(person_name)
                except AttributeError as ae:
                    eprint('Cinetixx unable to supply correct data: ' + str(ae.args))
        # end of MovieDetails.DTORMovie[0]

        movie["description_short"] = ""
        movie["description"] = ""
        temp_text = ""
        if hasattr(result, 'TextList') and len(result.TextList) > 0:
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

        if hasattr(result, 'Flag3D'):
            movie["flag3D"] = result.Flag3D
        else:
            movie["flag3D"] = None

        if hasattr(result, 'FlagDigital'):
            movie["flagDigital"] = result.FlagDigital
        else:
            movie["flagDigital"] = None

        # sometimes the links are something like "n/a" or "http://n/a"
        movie["website"] = ""
        if hasattr(result, 'LinkMovieInfo') and result.LinkMovieInfo:
            if result.LinkMovieInfo[0:4] == 'http' and result.LinkMovieInfo != 'http://n/a':
                if self.check_if_trailer_link(result.LinkMovieInfo):
                    movie["trailer"] = result.LinkMovieInfo
                else:
                    movie["website"] = result.LinkMovieInfo

        # another location is MovieDetails.Link - check there too
        if not movie.get("website") and hasattr(dtor_movie, 'Link') and dtor_movie.Link:
            if dtor_movie.Link[0:4] == 'http' and dtor_movie.Link != 'http://n/a':
                if self.check_if_trailer_link(dtor_movie.Link):
                    movie["trailer"] = dtor_movie.Link
                else:
                    movie["website"] = dtor_movie.Link

        movie["Images"] = []
        if hasattr(result, 'Images') and len(result.Images) > 0:
            # only use first artwork, skip all other
            has_artwork = False
            for image in result.Images[0]:
                img = {
                    "external_id": image._ImageId,
                    "link_url": image.Link,
                    "is_imported": 1
                }
                if image.Key and image.Key.startswith("WEB_ARTWORK"):
                    img['is_artwork'] = 1
                else:
                    img['is_artwork'] = 0

                if img['is_artwork'] == 0 or not has_artwork:
                    movie["Images"].append(img)
                    if img['is_artwork'] == 1:
                        has_artwork = True

        return movie

    def check_if_trailer_link(self, url):
        """ return true if this link points to an YouTube url (probably a trailer than and no movie website
        """
        if not url:
            return False
        if re.compile(".+://(\w+.)?youtube\.(de|com)/.+").match(url):
            return True
        if re.compile(".+://youtu\.be/.+").match(url):
            return True
        if re.compile(".+://(\w+.)?vimeo\.(de|com)/.+").match(url):
            return True
        return False

    # returns movie and movie_version objects with all movie properties and images
    # tested ok
    def get_movie_version(self, event_id):
        """ This method calls the ws method GetEventInformation to get a movie_version object
            It does not call the GetMovieInformation method to query base movie data - this must be
            done manually for all movies needed (to not call getMovieInformation too often)
        """
        event_info = self.client.service.GetEventInformation(eventId=event_id)
        self.dump_xml_to_file('GetEventInformation_' + str(event_id) + '.txt', event_info)

        m_version = {}

        if not hasattr(event_info, '_EventId'):
            eprint('MISSING _EVENTID FOR GetEventIformation: ' + str(event_id))
            self.dump_xml_to_file('GetEventInformation_' + str(event_id) + '.txt', event_info, True)
            return None

        m_version["external_id"] = event_info._EventId

        if hasattr(event_info, 'Name') and event_info.Name:
            m_version["title"] = event_info.Name.strip()
        else:
            m_version["title"] = None

        if hasattr(event_info, 'ShortName') and event_info.ShortName:
            m_version["short_name"] = event_info.ShortName.strip()
        else:
            m_version["short_name"] = None

        if hasattr(event_info, 'Category1') and event_info.Category1:
            m_version["category"] = event_info.Category1.strip()
        else:
            m_version["category"] = None

        if hasattr(event_info, 'VersionType') and event_info.VersionType:
            m_version["version"] = event_info.VersionType.strip()
        else:
            m_version["version"] = None

        if hasattr(event_info, 'Language') and event_info.Language:
            m_version["language"] = event_info.Language.strip()
            # print(safe_str(m_version["language"]))
            if m_version["language"] == "english/german":
                m_version["language"] = "Deutsch, Englisch"
        else:
            m_version["language"] = None

        if hasattr(event_info, 'Flag3D'):
            m_version["flag3D"] = event_info.Flag3D
        else:
            m_version["flag3D"] = None

        if hasattr(event_info, 'FlagDigital'):
            m_version["flagDigital"] = event_info.FlagDigital
        else:
            m_version["flagDigital"] = None

        m_version["duration_minutes"] = event_info.Duration
        m_version["start_time"] = self._set_timezone(event_info.DateFrom)
        m_version["end_time"] = self._set_timezone(event_info.DateUntil)

        m_version["description_short"] = None
        m_version["description"] = None
        tmp_text = ""
        for text_tuple in event_info.TextList:
            for dto_text in text_tuple[1]:
                if 'Text' in dto_text and dto_text.Text != 'Dummy':
                    if dto_text.Type == "WEB_TEXT_1":
                        m_version["description_short"] = dto_text.Text.strip()
                    else:
                        if tmp_text:
                            tmp_text += "\n" + dto_text.Text.strip()
                        else:
                            tmp_text = dto_text.Text.strip()
        if m_version["description_short"]:
            m_version["description"] = m_version["description_short"] + "\n" + tmp_text
        else:
            m_version["description"] = tmp_text
        m_version["description"] = m_version["description"].strip()

        m_version["movie_ids"] = event_info.MovieIds[0]

        return m_version

    def get_movies_for_period(self, start_date, no_days):
        end_date = start_date + timedelta(days=no_days)
        result = self.client.service.GetEventsForCinema(cinemaId=self.get_cinema_id(), dateFrom=start_date, dateUntil=end_date)
        self.dump_xml_to_file('GetEventsForCinema_' + str(self.get_cinema_id()) + '.txt', result)

        events = []

        if result.Events:
            for event in result.Events.DTOEventShort:
                events.append(event._EventId)
        return events

    # tested ok
    def get_shows_for_event(self, event_id, start_date, no_days):
        end_date = start_date + timedelta(days=no_days)
        result = self.client.service.GetShowsForEvent(eventId=event_id, dateFrom=start_date, dateUntil=end_date)
        self.dump_xml_to_file('GetShowsForEvent_' + str(event_id) + '.txt', result)

        shows = []
        if result.Shows:
            for show in result.Shows:
                shows.append((show[1])[0]._ShowId)
        return shows

    def get_shows_for_period(self, start_date, no_days):
        end_date = start_date + timedelta(days=no_days)
        print("query ws for shows from %s until %s" % (str(start_date), str(end_date)))
        result = self.client.service.GetShowsForCinema(cinemaId=self.get_cinema_id(), dateFrom=start_date, dateUntil=end_date)
        self.dump_xml_to_file('GetShowsForCinema_' + str(self.get_cinema_id()) + '.txt', result)
        shows = []
        if result.ShowInfoList:
            for entry in result.ShowInfoList[0]:
                show = {
                    "external_id": entry.ShowId,
                    "movie_id": entry.MovieId,
                    "start_time": self._set_timezone(entry.Beginning),
                    "auditorium": entry.Auditorium,
                    "duration_minutes": entry.Duration
                }
                try:
                    if hasattr(entry, 'LanguageVersion') and entry.LanguageVersion:
                        self.map_language_version(show, entry.LanguageVersion.strip())
                    else:
                        show["lang_version"] = ""
                        show["version"] = ""
                        show["language"] = ""

                    # call self.client.service.GetShowInformation( showId=entry.ShowId ) for extra information,
                    # needed to get associated event id
                    result_info = self.get_show_information(entry.ShowId)
                    if result_info:
                        show['event'] = result_info.EventId
                        show["bookable"] = result_info.FlagBookable
                        # skip rest of data, not needed
                    # found unicode in lang_version: e.g. "Englisch/Französisch" - str() does not work there!
                    # http://code.activestate.com/recipes/466341-guaranteed-conversion-to-unicode-or-byte-string/
                    print("got show: sid=%s, mid=%s, start=%s, langver=%s" % (str(show["external_id"]), str(show["movie_id"]), str(show["start_time"]), safe_str(show["lang_version"])))
                    shows.append(show)
                except Exception as e:
                    eprint("ERROR checking movie with id %s:" % (str(show["movie_id"])), e)
        return shows

    def get_show_information(self, show_id):
        result = self.client.service.GetShowInformation(showId=show_id)
        self.dump_xml_to_file('GetShowInformation_' + str(show_id) + '.txt', result)
        return result

    def map_language_version(self, show, language_version):
        show["lang_version"] = language_version
        tmp_str = show["lang_version"].split(",", 1)
        if len(tmp_str) == 2:
            show["version"] = tmp_str[0]
            show["language"] = tmp_str[1].strip()
        elif len(tmp_str) == 1:
            eprint("WARN show: sid=%s, mid=%s, langver='%s' has only partial language information" % (str(show["external_id"]), str(show["movie_id"]), safe_str(show["lang_version"])))
            show["language"] = tmp_str[0]
            if tmp_str[0] == 'Originalversion':
                show["version"] = 'OV'
            elif tmp_str[0] == 'Deutsch':
                show["version"] = 'D'
            elif tmp_str[0] == 'Englisch':
                show["version"] = 'E'
            else:
                show["version"] = 'OV'
        else:
            eprint("WARN show: sid=%s, mid=%s, langver='%s' has completly unexpected language version" % (str(show["external_id"]), str(show["movie_id"]), safe_str(show["lang_version"])))
            show["version"] = 'OV'
            show["language"] = tmp_str[0]

    def dump_xml_to_file(self, filename, xml_str, force_debug=False):
        if force_debug or self.debug:
            f = open('xx_' + filename, 'w')
            f.write(str(xml_str))
            f.close()

    def _set_timezone(self, date):
        if not date or date.tzinfo:
            return date
        tz_dt = self.default_timezone.localize(date, is_dst=None)
        return tz_dt

## Testing Section
# import config
# query = WebserviceQuery(config.webservice)
# sputnikId = query.get_cinema_id()
# query.getAllAuditoriums(cinema_id=sputnikId)

# startDate = datetime.now()
# startDate = datetime.now() + timedelta( days=-7 )
# query.getMoviesForPeriod(startDate, 7)

# event=1300744728 # 1328914512
# query.getMovieInformation(event)
# query.getShowsForEvent(event, startDate, 20)
# query.getAllShows(sputnikId, startDate, 7)

# show = 1326929195
# query.getShowInformation(show)
# query.getEventDetails(1329080969) # 1329080969
