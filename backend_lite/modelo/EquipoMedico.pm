package modelo::EquipoMedico;

use strict;
use warnings;

sub new {
    my ($class, $codigo, $nombre, $fabricante, $precio_unitario, $cantidad, $fecha_ingreso, $nivel_minimo) = @_;

    my $self = {
        codigo          => $codigo,
        nombre          => $nombre,
        fabricante      => $fabricante,
        precio_unitario => $precio_unitario,
        cantidad        => $cantidad,
        fecha_ingreso   => $fecha_ingreso,
        nivel_minimo    => $nivel_minimo,
    };

    bless $self, $class;
    return $self;
}

sub get_codigo {
    my ($self) = @_;
    return $self->{codigo};
}

sub set_codigo {
    my ($self, $codigo) = @_;
    $self->{codigo} = $codigo;
}

sub get_nombre {
    my ($self) = @_;
    return $self->{nombre};
}

sub set_nombre {
    my ($self, $nombre) = @_;
    $self->{nombre} = $nombre;
}

sub get_fabricante {
    my ($self) = @_;
    return $self->{fabricante};
}

sub set_fabricante {
    my ($self, $fabricante) = @_;
    $self->{fabricante} = $fabricante;
}

sub get_precio_unitario {
    my ($self) = @_;
    return $self->{precio_unitario};
}

sub set_precio_unitario {
    my ($self, $precio_unitario) = @_;
    $self->{precio_unitario} = $precio_unitario;
}

sub get_cantidad {
    my ($self) = @_;
    return $self->{cantidad};
}

sub set_cantidad {
    my ($self, $cantidad) = @_;
    $self->{cantidad} = $cantidad;
}

sub get_fecha_ingreso {
    my ($self) = @_;
    return $self->{fecha_ingreso};
}

sub set_fecha_ingreso {
    my ($self, $fecha_ingreso) = @_;
    $self->{fecha_ingreso} = $fecha_ingreso;
}

sub get_nivel_minimo {
    my ($self) = @_;
    return $self->{nivel_minimo};
}

sub set_nivel_minimo {
    my ($self, $nivel_minimo) = @_;
    $self->{nivel_minimo} = $nivel_minimo;
}

sub to_string {
    my ($self) = @_;
    return "Codigo: " . $self->{codigo}
         . " | Nombre: " . $self->{nombre}
         . " | Fabricante: " . $self->{fabricante}
         . " | Precio: " . $self->{precio_unitario}
         . " | Cantidad: " . $self->{cantidad}
         . " | Fecha ingreso: " . $self->{fecha_ingreso}
         . " | Nivel minimo: " . $self->{nivel_minimo};
}

1;