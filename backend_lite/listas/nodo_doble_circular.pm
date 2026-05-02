package listas::nodo_doble_circular;

use strict;
use warnings;

sub new {
    my ($class, $data) = @_;

    my $self = {
        data      => $data,
        siguiente => undef,
        anterior  => undef,
    };

    bless $self, $class;
    return $self;
}

sub get_data {
    my ($self) = @_;
    return $self->{data};
}

sub set_data {
    my ($self, $data) = @_;
    $self->{data} = $data;
}

sub get_siguiente {
    my ($self) = @_;
    return $self->{siguiente};
}

sub set_siguiente {
    my ($self, $sig) = @_;
    $self->{siguiente} = $sig;
}

sub get_anterior {
    my ($self) = @_;
    return $self->{anterior};
}

sub set_anterior {
    my ($self, $ant) = @_;
    $self->{anterior} = $ant;
}

1;