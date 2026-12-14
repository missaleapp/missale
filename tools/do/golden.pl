#!/usr/bin/perl
# Runs Divinum Officium's own Mass engine (1960 rubrics, low Mass) for every
# day of the given years and prints, per day, one JSON line with what the
# app needs to put the Mass together: the winning office, where each proper
# comes from (file|section), the commemorations in order, Gloria, Credo,
# Preface, Communicantes, dismissal...
#
#   PERL5LIB=<dir of CGI.pm> perl golden.pl <DO>/web/cgi-bin 2024 2025 > days.jsonl
#   PERL5LIB=<dir of CGI.pm> perl golden.pl <DO>/web/cgi-bin 2024-03-31 > day.jsonl
#
# Where DO picks a text, this script mirrors the choice to learn its source,
# and checks the mirrored text against DO's own output; a mismatch is
# reported on STDERR.
use utf8;
use strict;
no strict 'refs';
use warnings;
no warnings qw(redefine once uninitialized);
use FindBin;
use JSON::PP;
use Time::Local;

my $cgi;
BEGIN {
  $cgi = shift @ARGV or die "usage: golden.pl <DO cgi-bin> <from-year|date> [to-year]\n";
  # The feasts of particular calendars' files (below), given relative to the
  # caller's folder: absolute before DO's chdir.
  require Cwd;
  for (qw(MISSALE_LOCAL MISSALE_OVERLAY)) {
    $ENV{$_} = Cwd::abs_path($ENV{$_}) if $ENV{$_};
  }
}
use lib $cgi;
chdir "$cgi/missa" or die $!;
our $Bin = $FindBin::Bin = "$cgi/missa";
use CGI;
use DivinumOfficium::Main qw(vernaculars liturgical_color);
use DivinumOfficium::LanguageTextTools
  qw(prayer translate load_languages_data omit_regexp suppress_alleluia process_inline_alleluias alleluia_ant ensure_single_alleluia ensure_double_alleluia);
use DivinumOfficium::RunTimeOptions qw(check_version check_language);
use DivinumOfficium::Date qw(monthday leapyear);
our $missa = 1;
our $officium = 'missa.pl';
binmode(STDOUT, ':encoding(utf-8)');
binmode(STDERR, ':encoding(utf-8)');
require "$Bin/../DivinumOfficium/SetupString.pl";
require "$Bin/../horas/horascommon.pl";
require "$Bin/../DivinumOfficium/dialogcommon.pl";
require "$Bin/../horas/webdia.pl";
require "$Bin/../DivinumOfficium/setup.pl";
require "$Bin/ordo.pl";
require "$Bin/propers.pl";
our $q = new CGI('');
getini('missa');
# Relative, so that DO's s/missa/horas/ (to reach the Commons) cannot hit a
# "missa" elsewhere in the absolute path.
our $datafolder = '../../www/missa';
loadsetup('');
set_runtime_options('general');
set_runtime_options('parameters');
load_languages_data('Latin', 'Latin', 'English', 'Rubrics 1960 - 1960', 1);

our ($version, $lang1, $lang2, $langfb) = ('Rubrics 1960 - 1960', 'Latin', 'Latin', 'English');
our ($winner, $commune, $commemoratio, $commemoratio1, $commemorated, @commemoentries, %winner, %commune);
our ($rule, $communerule, $rank, @dayname, $dayofweek, $day, $month, $year, $votive, $transfervigil);
our (%cc, @s, $solemn);
$solemn = 0;

# --- where texts come from -------------------------------------------------

sub strip {    # a file id: no extension, no "Sancti/../" detour
  my $f = shift;
  $f =~ s/\.txt$//;
  $f =~ s{^[^/]+/\.\./}{};
  $f;
}

# The files whose sections make up DO's officestring() of $fname, in
# priority order: in the time after Pentecost a monthly file (e.g. the
# September Ember days, Tempora/093-3) overlays the week's file.
sub view {
  my $fname = shift;
  return () unless $fname;
  $fname .= '.txt' unless $fname =~ /\.txt$/;
  my @f;
  unless ($fname !~ m{^Tempora[^/]*/(?:Pent|Epi)} || $fname =~ m{^Tempora[^/]*/Pent0[1-5]}) {
    my $md = monthday($day, $month, $year, 1, 0);
    push @f, "Tempora/$md.txt" if $md && %{setupstring('Latin', "Tempora/$md.txt") || {}};
  }
  (@f, $fname);
}

sub get {    # (file, text) of the first file in the view having $key
  my ($key, @view) = @_;
  for my $f (@view) {
    my $s = setupstring('Latin', $f);
    return ($f, $s->{$key}) if $s && $s->{$key};
  }
  ();
}
sub has { my ($key, @view) = @_; for (@view) { my $s = setupstring('Latin', $_); return 1 if $s && exists $s->{$key} } 0 }
sub src { my ($f, $key) = @_; $f ? strip($f) . "|$key" : '' }

sub sunday_view {
  my $alt = shift;
  my $name = "$dayname[0]-0";
  $name = 'Epi1-0a' if $alt && $name =~ /(Epi1|Nat)/i;
  $name = 'Pent01-0a' if $alt && $name =~ /Pent01/i;
  view("Tempora/$name.txt");
}

# Mirrors getitem(): the winner, its Common, then the Sunday (for Tempora).
sub item_source {
  my $type = shift;
  my $pick = sub {
    my @v = @_;
    my $key = $type;
    $key = 'GradualeP' if $type =~ /Graduale/ && $dayname[0] =~ /Pasc/ && has('GradualeP', @v);
    $key = 'Tractus' if $type =~ /Graduale/ && $dayname[0] =~ /Quad/i && has('Tractus', @v);
    my ($f) = get($key, @v);
    $f ? src($f, $key) : '';
  };
  my $s = $pick->(view($winner)) || $pick->(view($commune));
  if (!$s && $winner =~ /Tempora/) {
    my @v = sunday_view(1);
    my $key = ($type =~ /Graduale/ && $dayofweek > 0 && has('GradualeF', @v)) ? 'GradualeF' : $type;
    my ($f) = get($key, @v);
    $s = src($f, $key);
  }
  $s;
}

# Mirrors the choice of the main prayer in oratio().
sub prayer_source {
  my $type = shift;
  my @v = view($winner);
  @v = sunday_view(1) if $rule =~ /Oratio Dominica/i && !has($type, view($winner));
  my $key = ($dayofweek > 0 && has($type . 'W', @v)) ? $type . 'W' : $type;
  my ($f) = get($key, @v);
  if (!$f && $commune) { ($f) = get($type, view($commune)); $key = $type; }
  ($f) = get($type, sunday_view(0)) if !$f && $winner =~ /tempora/i;
  src($f, $key);
}

# Mirrors getcommemoratio(): the office's own prayer, else its Common's,
# else (Oratio Dominica) the Sunday's.
sub office_source {
  my ($wday, $type) = @_;
  my @v = view($wday);
  my %w = %{officestring('Latin', $wday)};
  my @rank = split(';;', $w{Rank});
  my ($f) = get($type, @v);
  return src($f, $type) if $f;
  if ($rank[3] =~ /(ex|vide)\s+(.*)\s*$/i) {
    my $c = $2;
    $c .= 'p' if $c =~ /^C[0-9]+$/ && $dayname[0] =~ /Pasc/i;
    $c = "Commune/$c" if $c =~ /(?:[a-z\s]*\/)?C[0-9]+/;
    ($f) = get($type, view("$c.txt"));
    return src($f, $type) if $f;
  }
  if ($w{Rule} =~ /Oratio Dominica/i) {
    (my $s = $wday) =~ s/\-[0-9]/-0/;
    $s =~ s/Epi1\-0/Epi1-0a/;
    my @sv = view($s);
    my $key = has($type . 'W', @sv) ? $type . 'W' : $type;
    ($f) = get($key, @sv);
    return src($f, $key);
  }
  '';
}

# The commemorations oratio() collects, recorded as they enter %cc.
my ($pending, %ccsource);
my $orig_getcommemoratio = \&getcommemoratio;
*getcommemoratio = sub {
  my ($wday, $type) = @_;
  my $r = $orig_getcommemoratio->(@_);
  $pending = { of => strip($wday), text => office_source($wday, $type) } if $r;
  $r;
};
my $orig_commemoratio = \&commemoratio;
*commemoratio = sub {
  my ($item, $type) = @_;
  my $file =
      $item =~ /winner/i ? $winner
    : $item =~ /commemoratio1/i ? $commemoratio1
    : $item =~ /commemoratio/i ? $commemoratio
    : $commemorated;
  my ($f) = get("Commemoratio $type", view($file));
  $pending = { of => strip($file), text => src($f, "Commemoratio $type") };
  $orig_commemoratio->(@_);
};
my $orig_setcc = \&setcc;
*setcc = sub {
  my %before = map { $_ => 1 } keys %cc;
  $orig_setcc->(@_);
  $ccsource{$_} = $pending for grep { !$before{$_} } keys %cc;
};

sub collects {
  my $type = shift;
  %ccsource = ();
  my $text = oratio('Latin', $type);
  my @c;
  my %w = %winner;
  push @c, { of => strip($winner), text => src($winner, "$type Vigilia") } if exists $w{"$type Vigilia"} && $rule =~ /Vigilia/i;
  push @c, map { $ccsource{$_} } grep { /^\d+$/ && $_ > 999 } sort keys %cc;
  (\@c, $text);
}

# Mirrors prefatio(): returns the preface name and its insertion, if any.
sub preface {
  my $r = $rule;
  my $wr = $winner{Rule};
  unless ($r =~ /Prefatio=/i || $communerule =~ /Prefatio/i) {
    for my $c (@commemoentries) {
      my $f = $c =~ /\.txt$/ ? $c : "$c.txt";
      my %c = %{setupstring('Latin', $f)};
      if ($c{Rule} =~ /Prefatio=([a-z0-9]+)(=.*?;)?/i) { $r .= "\nPrefatio=$1$2"; $wr .= "\nPrefatio=$1$2"; last; }
    }
  }
  my $name =
      ($r =~ /Prefatio1960=([a-z0-9]+)/i) ? $1
    : ($r =~ /Prefatio=([a-z0-9]+)/i || $communerule =~ /Prefatio=([a-z0-9]+)/i) ? $1
    : ($dayname[0] =~ /Adv[1-4]/i) ? 'Adv'
    : (($month == 12 && $day > 24) || ($month == 1 && $day == 1)) ? 'Nat'
    : ($month == 1 && $day > 5 && $day < 14) ? 'Epi'
    : ($dayname[0] =~ /Quad[1-4]/i) ? 'Quad'
    : ($dayname[0] =~ /Quad[56]/i) ? 'Quad5'
    : ($dayname[0] =~ /Pasc[0-4]/i || ($dayname[0] =~ /Pasc5/i && $dayofweek < 4)) ? 'Pasch'
    : (($dayname[0] =~ /Pasc5/i && $dayofweek > 3) || $dayname[0] =~ /Pasc6/i) ? 'Asc'
    : ($dayname[0] =~ /Pasc7/i) ? 'Spiritu'
    : ($winner{Rank} =~ /Beata.*?Maria.*?Virg/i) ? 'Maria'
    : ($commune =~ /C1$/i || $commune =~ /C[234]b/) ? 'Apostolis'
    : ($votive =~ /Defunct|C9/i) ? 'Defunctorum'
    : ($dayofweek == 0) ? 'Trinitate'
    : 'Communis';
  my $insert = $wr =~ /prefatio=(.*?)=(.*?);/i ? $2 : undef;
  ($name, $insert);
}

sub communicantes_name {
  local $_ = $dayname[0];
  my $n =
      (($month == 12 && $day > 24) || ($month == 1 && $day == 1)) ? 'Nat'
    : ($month == 1 && $day == 6) ? 'Epi'
    : (/Pasc0/) ? 'Pasc'
    : (/Pasc5/ && $dayofweek == 4) ? 'Asc'
    : (/Pasc7/i || (/Pasc6/ && $dayofweek == 6)) ? 'Pent'
    : 'common';
  $n;
}

# Fingerprint for comparing the mirrored source with DO's output: the first
# letters, without markup and parenthesised parts.
sub fp {
  my ($t, $whole) = @_;
  $t =~ s/^.*\bN\.//s unless $whole;    # DO puts the name in for N.
  $t =~ s/<[^>]*>//g;
  $t =~ s/\([^()]*\)//g;
  $t =~ s/^[!\$&].*$//mg;
  $t =~ s/^\s*[A-Za-z]\.\s//mg;
  $t =~ s/[^\p{L}]//g;
  $whole ? lc $t : lc substr($t, 0, 40);
}

sub check {
  my ($date, $what, $source, $text) = @_;
  return unless $source;
  my ($f, $key) = split /\|/, $source;
  my %s = %{setupstring('Latin', "$f.txt")};
  my $mine = fp($s{$key});
  my $theirs = fp($text, 1);    # DO's text may start with other parts (Flectamus genua)
  return unless $mine && index($theirs, substr($mine, 0, 25)) < 0;
  print STDERR "$date $what: $source does not match DO's text\n  mine:   $mine\n  theirs: ",
    substr($theirs, 0, 100), "\n";
}

# Some of DO's labels come back as undecoded UTF-8 bytes.
sub decoded { my $s = shift; utf8::decode($s) unless utf8::is_utf8($s); $s }

# --- one day -------------------------------------------------------------

my $json = JSON::PP->new->canonical->utf8(0);

# Source fixes, applied after DO has chosen the day's office.
sub fix_sources {
  # The days in the Christmas octave take their parts from the Mass of the
  # day (Sancti/12-25m3), but Tempora/Nat28 names Sancti/12-25, which has
  # no texts (DO then shows "Oratio missing").
  if ($commune =~ m{Sancti/12-25.txt$}) {
    $commune = 'Sancti/12-25m3.txt';
    %commune = %{officestring('Latin', $commune)};
  }
}

# One Mass of the day: DO's Mass number $n (Christmas, All Souls and Holy
# Thursday have several).
sub mass_record {
  my ($y, $m, $d, $n) = @_;
  my $date = sprintf('%04d-%02d-%02d', $y, $m, $d);
  $votive = '';
  $transfervigil = '';
  our $missanumber = $n;
  precedence(sprintf('%02d-%02d-%04d', $m, $d, $y));
  fix_sources();
  my %r = (
    date => $date,
    week => $dayname[0],
    winner => strip($winner),
    rank => decoded(rankname('Latin')),
    title => (split(/;;/, $winner{Rank}))[0] || $winner{Officium},
  );
  $r{commune} = strip($commune) if $commune;
  $r{requiem} = JSON::PP::true if $votive =~ /Defunct/;

  my %items;
  for my $type (qw(Introitus Lectio Graduale Evangelium Offertorium Communio)) {
    $items{$type} = item_source($type);
    check($date, $type, $items{$type}, getitem($type, 'Latin'));
  }
  if (exists $winner{Sequentia}) {
    $items{Sequentia} = src((get('Sequentia', view($winner)))[0], 'Sequentia');
  } elsif ($communerule =~ /Sequentia/i && exists $commune{Sequentia}) {
    $items{Sequentia} = src((get('Sequentia', view($commune)))[0], 'Sequentia');
  }
  $items{'Super populum'} = item_source('Super populum') if $rule =~ /Super pop/i;
  for my $type (qw(Oratio Secreta Postcommunio)) {
    $items{$type} = prayer_source($type);
    my ($c, $text) = collects($type);
    check($date, $type, $items{$type}, $text);
    $r{commemorations}{$type} = $c if @$c;
  }
  $r{propers} = \%items;
  $r{lessons} = $1 if $winner{Rule} =~ /LectioL([0-9])/i;

  @s = ();
  # At a Requiem the Ordinary itself leaves both out.
  $r{gloria} = ($votive =~ /Defunct/ || gloriflag()) ? JSON::PP::false : JSON::PP::true;
  $r{credo} = (Credo() || $votive =~ /Defunct/) ? JSON::PP::false : JSON::PP::true;
  my ($pref, $insert) = preface();
  $r{preface} = $pref;
  $r{prefaceInsert} = $insert if defined $insert;
  $r{communicantes} = communicantes_name();
  $r{hancIgitur} = JSON::PP::true if $dayname[0] =~ /Pasc[07]/;
  $r{passiontide} = JSON::PP::true if DeTemporePassionis();
  $r{paschaltide} = JSON::PP::true if $dayname[0] =~ /Pasc/i;
  $r{dismissal} =
      $dayname[0] =~ /Pasc0/i ? 'alleluia'
    : $votive =~ /Defunct|C9/i ? 'requiescant'
    : $rule =~ /^\s*Benedicamus Domino\s*$/mi ? 'benedicamus'
    : 'ite';
  $r{rule} = [grep { /\S/ } split /\n/, $rule];
  \%r;
}

# --- feasts of particular calendars -----------------------------------------
#
# Masses for feasts outside the general calendar (DO's USA calendar's, the
# Polish and Brazilian propers...), each tried on its day as if a particular
# calendar placed it there, the general calendar's Saint of the day
# commemorated: DO's own precedence then says whether it is said and with
# what. MISSALE_LOCAL names a JSON file {"MM-DD": ["Sancti/12-12n", ...],
# "Tempora/Pent03-4": ["Tempora/Pent03-4br"]} (a key of the Temporal puts the
# feast in that day's place); MISSALE_OVERLAY this missal's own DO files
# (tools/data/do/missa): a file DO lacks is read from there whole, by DO's
# own parser; for one DO has, their [Rank], [Rule] and [Officium] replace
# DO's (titles in Latin, a class).
our ($local_sday, $local_tday, $local_file);
my %local;
my %overlay;
my %own;    # file → its path from DO's Latin folder
if (my $path = $ENV{MISSALE_LOCAL}) {
  open my $fh, '<:encoding(UTF-8)', $path or die "$path: $!";
  %local = %{decode_json(do { local $/; <$fh> } =~ s/^\x{FEFF}//r)};
  close $fh;
  my $dir = $ENV{MISSALE_OVERLAY} || '';
  my $latin = Cwd::abs_path("$datafolder/Latin");
  for my $file (map {@$_} values %local) {
    my $f = "$dir/Latin/$file.txt";
    next unless $dir && -e $f;
    unless (-e "$latin/$file.txt") {
      require File::Spec;
      $own{$file} = File::Spec->abs2rel($f, $latin);
      next;
    }
    open my $o, '<:encoding(UTF-8)', $f or die "$f: $!";
    my ($section, %s);
    while (<$o>) {
      s/\r?\n$//;
      if (/^\[([^\]]+)\]\s*$/) { $section = $1; $s{$section} = ''; next; }
      $s{$section} .= "$_\n" if defined $section;
    }
    close $o;
    s/\n+$// for values %s;
    $overlay{$file} = {map { $_ => $s{$_} } grep { /^(Rank|Rule|Officium)$/ } keys %s};
  }
}
{
  my $orig = \&get_from_directorium;
  *get_from_directorium = sub {
    my ($subject, $version, $key) = @_;
    my $found = $orig->(@_);
    if ($local_tday && $subject eq 'tempora' && $key eq $local_tday) { return $local_file; }
    return $found unless $local_sday && $subject eq 'kalendar' && $key eq $local_sday;
    (my $f = $local_file) =~ s{^Sancti/}{};
    $found ? "$f~$found" : $f;
  };
  # DO looks for a Temporal file on disk before reading it.
  my $check = \&checklatinfile;
  *checklatinfile = sub {
    my ($ref) = @_;
    $own{strip($$ref)} ? 1 : $check->(@_);
  };
  my $setup = \&setupstring;
  *setupstring = sub ($$%) {
    my ($lang, $fname, @rest) = @_;
    my $id = strip($fname // '');
    my $s = $own{$id} && ($lang // '') eq 'Latin' ? $setup->($lang, $own{$id}, @rest) : $setup->(@_);
    my $o = $overlay{$id};
    if ($o && ref $s eq 'HASH' && ($lang // '') eq 'Latin') { $s->{$_} = $o->{$_} for keys %$o; }
    $s;
  };
}

sub day_record {
  my ($y, $m, $d) = @_;
  my $r = mass_record($y, $m, $d, 1);
  # The feasts of particular calendars on this day that DO would say: by
  # date, and by the day of the Temporal (DO's week and weekday).
  my $sday = sprintf('%02d-%02d', $m, $d);
  my $tday = "Tempora/$r->{week}-" . (gmtime(timegm(0, 0, 12, $d, $m - 1, $y)))[6];
  my @locals;
  for my $file (@{$local{$sday} || []}, @{$local{$tday} || []}) {
    local $local_sday = $file =~ /^Sancti/ ? $sday : '';
    local $local_tday = $file =~ /^Tempora/ ? $tday : '';
    local $local_file = $file;
    my $l = mass_record($y, $m, $d, 1);
    next unless $l->{winner} eq $file;
    delete @$l{qw(date week)};
    push @locals, $l;
  }
  # The day's own Mass once more, after the local runs (DO's state).
  $r = mass_record($y, $m, $d, 1) if @{$local{$sday} || []} || @{$local{$tday} || []};
  $r->{localMasses} = \@locals if @locals;
  # Further Masses of the day, if its office has numbered Masses (m1, m2...).
  if ($r->{winner} =~ /m1$/) {
    for (my $n = 2; -e "$datafolder/Latin/" . ($r->{winner} =~ s/m1$/m$n/r) . '.txt'; $n++) {
      my $other = mass_record($y, $m, $d, $n);
      delete @$other{qw(date week)};
      push @{$r->{otherMasses}}, $other;
    }
  }
  print $json->encode($r), "\n";
}

my ($from, $to) = @ARGV;
if ($from =~ /^(\d{4})-(\d\d)-(\d\d)$/) {
  day_record($1, $2, $3);
  exit;
}
$to ||= $from;
for my $y ($from .. $to) {
  for my $m (1 .. 12) {
    my $days = (31, (leapyear($y) ? 29 : 28), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)[$m - 1];
    day_record($y, $m, $_) for 1 .. $days;
  }
}
