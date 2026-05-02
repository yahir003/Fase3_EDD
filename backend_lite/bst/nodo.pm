package bst::nodo;

use strict;
use warnings;

sub new {
    my ($class, $data) = @_;

    my $self = {
        data  => $data,
        left  => undef,
        right => undef,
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

sub get_left {
    my ($self) = @_;
    return $self->{left};
}

sub set_left {
    my ($self, $left) = @_;
    $self->{left} = $left;
}

sub get_right {
    my ($self) = @_;
    return $self->{right};
}

sub set_right {
    my ($self, $right) = @_;
    $self->{right} = $right;
}

sub es_hoja {
    my ($self) = @_;
    return (!defined($self->{left}) && !defined($self->{right})) ? 1 : 0;
}

sub to_string {
    my ($self) = @_;

    my $tiene_izq = defined($self->{left}) ? "Si" : "No";
    my $tiene_der = defined($self->{right}) ? "Si" : "No";

    return "Nodo[data=" . $self->{data}->get_codigo()
         . ", hijo_izq=" . $tiene_izq
         . ", hijo_der=" . $tiene_der . "]";
}

1;