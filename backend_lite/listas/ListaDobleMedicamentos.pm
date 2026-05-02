package listas::ListaDobleMedicamentos;

use strict;
use warnings;

use listas::nodo_doble;

use constant Nodo => 'listas::nodo_doble';

sub new {
    my ($class) = @_;

    my $self = {
        cabeza => undef,
        cola   => undef,
        size   => 0,
    };

    bless $self, $class;
    return $self;
}

sub is_empty {
    my ($self) = @_;
    return !defined($self->{cabeza}) ? 1 : 0;
}

sub get_size {
    my ($self) = @_;
    return $self->{size};
}

sub insertar_final {
    my ($self, $medicamento) = @_;

    my $nuevo = Nodo->new($medicamento);

    if ($self->is_empty()) {
        $self->{cabeza} = $nuevo;
        $self->{cola} = $nuevo;
        $self->{size}++;
        print "Insertado medicamento '" . $medicamento->get_codigo() . "' como primero en la lista.\n";
        return;
    }

    $nuevo->set_anterior($self->{cola});
    $self->{cola}->set_siguiente($nuevo);
    $self->{cola} = $nuevo;
    $self->{size}++;

    print "Insertado medicamento '" . $medicamento->get_codigo() . "' al final de la lista.\n";
}

sub buscar {
    my ($self, $codigo) = @_;

    if ($self->is_empty()) {
        print "La lista de medicamentos esta vacia.\n";
        return undef;
    }

    my $actual = $self->{cabeza};

    while (defined($actual)) {
        if ($actual->get_data()->get_codigo() eq $codigo) {
            return $actual->get_data();
        }
        $actual = $actual->get_siguiente();
    }

    return undef;
}

sub eliminar {
    my ($self, $codigo) = @_;

    return 0 if $self->is_empty();

    my $actual = $self->{cabeza};

    while (defined($actual)) {
        if ($actual->get_data()->get_codigo() eq $codigo) {

            my $anterior = $actual->get_anterior();
            my $siguiente = $actual->get_siguiente();

            if (defined($anterior)) {
                $anterior->set_siguiente($siguiente);
            } else {
                $self->{cabeza} = $siguiente;
            }

            if (defined($siguiente)) {
                $siguiente->set_anterior($anterior);
            } else {
                $self->{cola} = $anterior;
            }

            $self->{size}--;
            return 1;  # 🔥 IMPORTANTE
        }

        $actual = $actual->get_siguiente();
    }

    return 0; # 🔥 IMPORTANTE
}

sub mostrar_adelante {
    my ($self) = @_;

    print "Lista doble de medicamentos (adelante):\n";

    if ($self->is_empty()) {
        print "(lista vacia)\n";
        return;
    }

    my $actual = $self->{cabeza};

    while (defined($actual)) {
        print $actual->get_data()->to_string() . "\n";
        $actual = $actual->get_siguiente();
    }
}

sub mostrar_atras {
    my ($self) = @_;

    print "Lista doble de medicamentos (atras):\n";

    if ($self->is_empty()) {
        print "(lista vacia)\n";
        return;
    }

    my $actual = $self->{cola};

    while (defined($actual)) {
        print $actual->get_data()->to_string() . "\n";
        $actual = $actual->get_anterior();
    }
}

sub mostrar_adelante_texto {
    my ($self) = @_;
    my $texto = "";

    my $actual = $self->{cabeza};

    while (defined($actual)) {
        $texto .= $actual->get_data()->to_string() . "\n";
        $actual = $actual->get_siguiente();
    }

    return $texto;
}

sub get_primero {
    my ($self) = @_;
    return $self->{cabeza};
}
sub insertar {
    my ($self, $medicamento) = @_;
    $self->insertar_final($medicamento);
}

1;