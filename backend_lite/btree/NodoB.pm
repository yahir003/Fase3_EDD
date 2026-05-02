package btree::NodoB;

use strict;
use warnings;

sub new {
    my ($class, $es_hoja) = @_;

    my $self = {
        claves     => [],
        hijos      => [],
        total      => 0,
        es_hoja    => $es_hoja,
    };

    bless $self, $class;
    return $self;
}

sub get_claves   { return $_[0]->{claves}; }
sub get_hijos    { return $_[0]->{hijos}; }
sub get_total    { return $_[0]->{total}; }
sub get_es_hoja  { return $_[0]->{es_hoja}; }

sub set_total    { $_[0]->{total} = $_[1]; }
sub set_es_hoja  { $_[0]->{es_hoja} = $_[1]; }

1;