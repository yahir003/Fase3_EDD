package modelo::Proveedor;

use strict;
use warnings;

sub new {
    my ($class, $nit, $nombre, $telefono, $direccion, $fecha_entrega, $numero_factura) = @_;

    my $self = {
        nit            => $nit,
        nombre         => $nombre,
        telefono       => $telefono,
        direccion      => $direccion,
        fecha_entrega  => $fecha_entrega,
        numero_factura => $numero_factura,
    };

    bless $self, $class;
    return $self;
}

sub get_nit {
    my ($self) = @_;
    return $self->{nit};
}

sub get_nombre {
    my ($self) = @_;
    return $self->{nombre};
}

sub get_telefono {
    my ($self) = @_;
    return $self->{telefono};
}

sub get_direccion {
    my ($self) = @_;
    return $self->{direccion};
}

sub get_fecha_entrega {
    my ($self) = @_;
    return $self->{fecha_entrega};
}

sub get_numero_factura {
    my ($self) = @_;
    return $self->{numero_factura};
}

sub set_nit {
    my ($self, $nit) = @_;
    $self->{nit} = $nit;
}

sub set_nombre {
    my ($self, $nombre) = @_;
    $self->{nombre} = $nombre;
}

sub set_telefono {
    my ($self, $telefono) = @_;
    $self->{telefono} = $telefono;
}

sub set_direccion {
    my ($self, $direccion) = @_;
    $self->{direccion} = $direccion;
}

sub set_fecha_entrega {
    my ($self, $fecha_entrega) = @_;
    $self->{fecha_entrega} = $fecha_entrega;
}

sub set_numero_factura {
    my ($self, $numero_factura) = @_;
    $self->{numero_factura} = $numero_factura;
}

sub to_string {
    my ($self) = @_;
    return "NIT: " . $self->{nit}
         . " | Nombre: " . $self->{nombre}
         . " | Telefono: " . $self->{telefono}
         . " | Direccion: " . $self->{direccion}
         . " | Fecha entrega: " . $self->{fecha_entrega}
         . " | Factura: " . $self->{numero_factura};
}

1;