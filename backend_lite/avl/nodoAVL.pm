package avl::NodoAVL;

use strict;
use warnings;

sub new {
    my ($class, $data) = @_;
    my $self = {
        data   => $data,
        left   => undef,
        right  => undef,
        height => 1,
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

sub get_height {
    my ($self) = @_;
    return $self->{height};
}

sub set_height {
    my ($self, $height) = @_;
    $self->{height} = $height;
}

sub es_hoja {
    my ($self) = @_;
    return (!defined($self->{left}) && !defined($self->{right})) ? 1 : 0;
}

sub to_string {
    my ($self) = @_;
    my $dato_txt = defined($self->{data}) ? $self->{data}->to_string() : "undef";
    my $izq = defined($self->{left}) ? "Si" : "No";
    my $der = defined($self->{right}) ? "Si" : "No";

    return "Nodo[" .
           $dato_txt .
           " | Altura: " . $self->{height} .
           " | Izq: " . $izq .
           " | Der: " . $der .
           "]";
}

1;