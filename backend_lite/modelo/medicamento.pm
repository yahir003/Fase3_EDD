package modelo::Medicamento;

use strict;
use warnings;

sub new {
    my ($class, $codigo, $nombre, $fabricante, $precio_unitario, $cantidad, $fecha_vencimiento, $nivel_minimo) = @_;

    my $self = {
        codigo            => $codigo,
        nombre            => $nombre,
        fabricante        => $fabricante,
        precio_unitario   => $precio_unitario,
        cantidad          => $cantidad,
        fecha_vencimiento => $fecha_vencimiento,
        nivel_minimo      => $nivel_minimo,
    };

    bless $self, $class;
    return $self;
}

sub get_codigo {
    my ($self) = @_;
    return $self->{codigo}; 
}

sub get_nombre {
    my ($self) = @_;
    return $self->{nombre};
}

sub get_fabricante {
    my ($self) = @_;
    return $self->{fabricante};
}

sub get_precio_unitario {
    my ($self) = @_;
    return $self->{precio_unitario};
}

sub get_cantidad {
    my ($self) = @_;
    return $self->{cantidad};
}

sub get_fecha_vencimiento {
    my ($self) = @_;
    return $self->{fecha_vencimiento};
}

sub get_nivel_minimo {
    my ($self) = @_;
    return $self->{nivel_minimo};
}

sub to_string {
    my ($self) = @_;
    return "Codigo: " . $self->{codigo}
         . " | Nombre: " . $self->{nombre}
         . " | Fabricante: " . $self->{fabricante}
         . " | Precio: " . $self->{precio_unitario}
         . " | Cantidad: " . $self->{cantidad}
         . " | Vencimiento: " . $self->{fecha_vencimiento}
         . " | Nivel minimo: " . $self->{nivel_minimo};
}

1;