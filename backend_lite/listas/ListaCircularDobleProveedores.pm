package listas::ListaCircularDobleProveedores;

use strict;
use warnings;

use listas::nodo_doble_circular;

use constant Nodo => 'listas::nodo_doble_circular';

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
    my ($self, $proveedor) = @_;

    my $nuevo = Nodo->new($proveedor);

    if ($self->is_empty()) {
        $nuevo->set_siguiente($nuevo);
        $nuevo->set_anterior($nuevo);

        $self->{cabeza} = $nuevo;
        $self->{cola}   = $nuevo;
        $self->{size}++;

        print "Insertado proveedor '" . $proveedor->get_nit() . "' como primero en la lista circular.\n";
        return;
    }

    $nuevo->set_anterior($self->{cola});
    $nuevo->set_siguiente($self->{cabeza});

    $self->{cola}->set_siguiente($nuevo);
    $self->{cabeza}->set_anterior($nuevo);

    $self->{cola} = $nuevo;
    $self->{size}++;

    print "Insertado proveedor '" . $proveedor->get_nit() . "' al final de la lista circular.\n";
}

sub buscar {
    my ($self, $nit) = @_;

    if ($self->is_empty()) {
        print "La lista circular de proveedores esta vacia.\n";
        return undef;
    }

    my $actual = $self->{cabeza};

    while (1) {
        if ($actual->get_data()->get_nit() eq $nit) {
            return $actual->get_data();
        }

        $actual = $actual->get_siguiente();
        last if $actual == $self->{cabeza};
    }

    return undef;
}

sub eliminar {
    my ($self, $nit) = @_;

    if ($self->is_empty()) {
        print "La lista circular de proveedores esta vacia. No hay nada que eliminar.\n";
        return;
    }

    my $actual = $self->{cabeza};

    while (1) {
        if ($actual->get_data()->get_nit() eq $nit) {

            if ($self->{size} == 1) {
                $self->{cabeza} = undef;
                $self->{cola}   = undef;
                $self->{size}--;
                print "Proveedor '$nit' eliminado correctamente.\n";
                return;
            }

            my $anterior  = $actual->get_anterior();
            my $siguiente = $actual->get_siguiente();

            $anterior->set_siguiente($siguiente);
            $siguiente->set_anterior($anterior);

            if ($actual == $self->{cabeza}) {
                $self->{cabeza} = $siguiente;
            }

            if ($actual == $self->{cola}) {
                $self->{cola} = $anterior;
            }

            $self->{size}--;
            print "Proveedor '$nit' eliminado correctamente.\n";
            return;
        }

        $actual = $actual->get_siguiente();
        last if $actual == $self->{cabeza};
    }

    print "El proveedor '$nit' no existe en la lista circular.\n";
}

sub mostrar_adelante {
    my ($self) = @_;

    print "Lista circular doble de proveedores (adelante):\n";

    if ($self->is_empty()) {
        print "(lista vacia)\n";
        return;
    }

    my $actual = $self->{cabeza};

    while (1) {
        print $actual->get_data()->to_string() . "\n";
        $actual = $actual->get_siguiente();
        last if $actual == $self->{cabeza};
    }
}

sub mostrar_atras {
    my ($self) = @_;

    print "Lista circular doble de proveedores (atras):\n";

    if ($self->is_empty()) {
        print "(lista vacia)\n";
        return;
    }

    my $actual = $self->{cola};

    while (1) {
        print $actual->get_data()->to_string() . "\n";
        $actual = $actual->get_anterior();
        last if $actual == $self->{cola};
    }
}

sub mostrar_adelante_texto {
    my ($self) = @_;
    my $texto = "";

    return $texto if $self->is_empty();

    my $actual = $self->{cabeza};

    while (1) {
        $texto .= $actual->get_data()->to_string() . "\n";
        $actual = $actual->get_siguiente();
        last if $actual == $self->{cabeza};
    }

    return $texto;
}

1;