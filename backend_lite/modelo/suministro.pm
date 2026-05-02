package modelo::suministro;

use strict;
use warnings;

sub new {
    my ($class, $codigo, $nombre, $cantidad, $precio, $proveedor) = @_;

    my $self = {
        codigo    => $codigo,
        nombre    => $nombre,
        cantidad  => $cantidad,
        precio    => $precio,
        proveedor => $proveedor,
    };

    bless $self, $class;
    return $self;
}

sub get_codigo    { return $_[0]->{codigo}; }
sub get_nombre    { return $_[0]->{nombre}; }
sub get_cantidad  { return $_[0]->{cantidad}; }
sub get_precio    { return $_[0]->{precio}; }
sub get_proveedor { return $_[0]->{proveedor}; }

sub set_codigo    { $_[0]->{codigo} = $_[1]; }
sub set_nombre    { $_[0]->{nombre} = $_[1]; }
sub set_cantidad  { $_[0]->{cantidad} = $_[1]; }
sub set_precio    { $_[0]->{precio} = $_[1]; }
sub set_proveedor { $_[0]->{proveedor} = $_[1]; }

sub to_string {
    my ($self) = @_;
    return "Suministro[" .
           "Codigo: " . $self->{codigo} .
           ", Nombre: " . $self->{nombre} .
           ", Cantidad: " . $self->{cantidad} .
           ", Precio: " . $self->{precio} .
           ", Proveedor: " . $self->{proveedor} .
           "]";
}

1;