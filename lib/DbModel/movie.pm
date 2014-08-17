#package Cinema::DbModel::news;
package DbModel::movie;
use DbModel -base;
#use Cinema::DbModel -base;

has table => 'movie';

has primary_key => 'id';
has title => 'title';
has original_title => 'originalTitle';
has short_descr => 'descriptionShort';
has long_descr => 'descriptionLong';
has genre => 'genre';
has year => 'year';
has cast => 'cast';
has country => 'country';
has director => 'director';
has durationMinutes => 'durationMinutes';
has website => 'website';
has trailer_link => 'trailerLink';
has producer => 'producer';
has rating => 'rating';
  
1;
