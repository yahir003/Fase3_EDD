package modelo::usuario;

use strict;
use warnings;

sub new {
    my ($class, $colegiado, $nombre, $password, $tipo_usuario, $especialidad, $departamento) = @_;

    my $self = {
        colegiado    => $colegiado,
        nombre       => $nombre,
        password     => $password,
        tipo_usuario => $tipo_usuario,
        especialidad => $especialidad,
        departamento => $departamento,
    };

    bless $self, $class;
    return $self;
}

sub get_colegiado { return $_[0]->{colegiado}; }
sub get_nombre { return $_[0]->{nombre}; }
sub get_password { return $_[0]->{password}; }
sub get_tipo_usuario { return $_[0]->{tipo_usuario}; }
sub get_especialidad { return $_[0]->{especialidad}; }
sub get_departamento { return $_[0]->{departamento}; }

sub to_string {
    my ($self) = @_;
    return "Usuario[" .
        "Colegiado: " . $self->{colegiado} .
        ", Nombre: " . $self->{nombre} .
        ", Tipo: " . $self->{tipo_usuario} .
        ", Especialidad: " . $self->{especialidad} .
        ", Departamento: " . $self->{departamento} .
        "]";
}

1;