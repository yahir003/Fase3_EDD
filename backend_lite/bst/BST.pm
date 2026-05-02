package bst::BST;

use strict;
use warnings;

use bst::nodo;

use constant Nodo => 'bst::nodo';

sub new {
    my ($class) = @_;

    my $self = {
        root => undef,
        size => 0,
    };

    bless $self, $class;
    return $self;
}

sub is_empty {
    my ($self) = @_;
    return !defined($self->{root}) ? 1 : 0;
}

sub get_size {
    my ($self) = @_;
    return $self->{size};
}

sub insertar {
    my ($self, $equipo) = @_;

    if (!defined($self->{root})) {
        $self->{root} = Nodo->new($equipo);
        $self->{size}++;
        print "Insertado equipo '" . $equipo->get_codigo() . "' como RAIZ del arbol.\n";
        return;
    }

    my $insertado = $self->_insertar_recursivo($self->{root}, $equipo);

    if ($insertado) {
        $self->{size}++;
    }
}

sub _insertar_recursivo {
    my ($self, $nodo_actual, $equipo) = @_;

    my $codigo_nuevo  = $equipo->get_codigo();
    my $codigo_actual = $nodo_actual->get_data()->get_codigo();

    if ($codigo_nuevo lt $codigo_actual) {
        if (!defined($nodo_actual->get_left())) {
            $nodo_actual->set_left(Nodo->new($equipo));
            print "Insertado equipo '$codigo_nuevo' a la IZQUIERDA de '$codigo_actual'.\n";
            return 1;
        } else {
            return $self->_insertar_recursivo($nodo_actual->get_left(), $equipo);
        }
    }
    elsif ($codigo_nuevo gt $codigo_actual) {
        if (!defined($nodo_actual->get_right())) {
            $nodo_actual->set_right(Nodo->new($equipo));
            print "Insertado equipo '$codigo_nuevo' a la DERECHA de '$codigo_actual'.\n";
            return 1;
        } else {
            return $self->_insertar_recursivo($nodo_actual->get_right(), $equipo);
        }
    }
    else {
        print "Advertencia: el equipo '$codigo_nuevo' ya existe en el arbol.\n";
        return 0;
    }
}

sub buscar {
    my ($self, $codigo) = @_;

    if ($self->is_empty()) {
        print "El arbol BST esta vacio.\n";
        return undef;
    }

    return $self->_buscar_recursivo($self->{root}, $codigo);
}

sub _buscar_recursivo {
    my ($self, $nodo_actual, $codigo) = @_;

    if (!defined($nodo_actual)) {
        return undef;
    }

    my $codigo_actual = $nodo_actual->get_data()->get_codigo();

    if ($codigo eq $codigo_actual) {
        return $nodo_actual->get_data();
    }
    elsif ($codigo lt $codigo_actual) {
        return $self->_buscar_recursivo($nodo_actual->get_left(), $codigo);
    }
    else {
        return $self->_buscar_recursivo($nodo_actual->get_right(), $codigo);
    }
}

sub eliminar {
    my ($self, $codigo) = @_;

    if ($self->is_empty()) {
        print "El arbol BST esta vacio. No hay nada que eliminar.\n";
        return;
    }

    my $equipo = $self->buscar($codigo);

    if (!defined($equipo)) {
        print "El equipo '$codigo' no existe en el arbol.\n";
        return;
    }

    $self->{root} = $self->_eliminar_recursivo($self->{root}, $codigo);
    $self->{size}--;
    print "Equipo '$codigo' eliminado correctamente.\n";
}

sub _eliminar_recursivo {
    my ($self, $nodo_actual, $codigo) = @_;

    if (!defined($nodo_actual)) {
        return undef;
    }

    my $codigo_actual = $nodo_actual->get_data()->get_codigo();

    if ($codigo lt $codigo_actual) {
        $nodo_actual->set_left(
            $self->_eliminar_recursivo($nodo_actual->get_left(), $codigo)
        );
        return $nodo_actual;
    }
    elsif ($codigo gt $codigo_actual) {
        $nodo_actual->set_right(
            $self->_eliminar_recursivo($nodo_actual->get_right(), $codigo)
        );
        return $nodo_actual;
    }
    else {
        if ($nodo_actual->es_hoja()) {
            return undef;
        }
        elsif (!defined($nodo_actual->get_left())) {
            return $nodo_actual->get_right();
        }
        elsif (!defined($nodo_actual->get_right())) {
            return $nodo_actual->get_left();
        }
        else {
            my $sucesor = $self->_encontrar_minimo($nodo_actual->get_right());
            my $equipo_sucesor = $sucesor->get_data();

            $nodo_actual->set_data($equipo_sucesor);
            $nodo_actual->set_right(
                $self->_eliminar_recursivo(
                    $nodo_actual->get_right(),
                    $equipo_sucesor->get_codigo()
                )
            );

            return $nodo_actual;
        }
    }
}

sub _encontrar_minimo {
    my ($self, $nodo) = @_;

    if (!defined($nodo->get_left())) {
        return $nodo;
    }

    return $self->_encontrar_minimo($nodo->get_left());
}

sub recorrido_inorden {
    my ($self) = @_;

    print "Recorrido INORDEN:\n";

    if ($self->is_empty()) {
        print "(arbol vacio)\n";
        return;
    }

    $self->_inorden_recursivo($self->{root});
}

sub _inorden_recursivo {
    my ($self, $nodo_actual) = @_;
    return if !defined($nodo_actual);

    $self->_inorden_recursivo($nodo_actual->get_left());
    print $nodo_actual->get_data()->to_string() . "\n";
    $self->_inorden_recursivo($nodo_actual->get_right());
}

sub recorrido_preorden {
    my ($self) = @_;

    print "Recorrido PREORDEN:\n";

    if ($self->is_empty()) {
        print "(arbol vacio)\n";
        return;
    }

    $self->_preorden_recursivo($self->{root});
}

sub _preorden_recursivo {
    my ($self, $nodo_actual) = @_;
    return if !defined($nodo_actual);

    print $nodo_actual->get_data()->to_string() . "\n";
    $self->_preorden_recursivo($nodo_actual->get_left());
    $self->_preorden_recursivo($nodo_actual->get_right());
}

sub recorrido_postorden {
    my ($self) = @_;

    print "Recorrido POSTORDEN:\n";

    if ($self->is_empty()) {
        print "(arbol vacio)\n";
        return;
    }

    $self->_postorden_recursivo($self->{root});
}

sub _postorden_recursivo {
    my ($self, $nodo_actual) = @_;
    return if !defined($nodo_actual);

    $self->_postorden_recursivo($nodo_actual->get_left());
    $self->_postorden_recursivo($nodo_actual->get_right());
    print $nodo_actual->get_data()->to_string() . "\n";
}

sub recorrido_inorden_texto {
    my ($self) = @_;
    my $texto = "";

    $self->_inorden_texto_recursivo($self->{root}, \$texto);

    return $texto;
}

sub _inorden_texto_recursivo {
    my ($self, $nodo_actual, $texto_ref) = @_;
    return if !defined($nodo_actual);

    $self->_inorden_texto_recursivo($nodo_actual->get_left(), $texto_ref);
    $$texto_ref .= $nodo_actual->get_data()->to_string() . "\n";
    $self->_inorden_texto_recursivo($nodo_actual->get_right(), $texto_ref);
}



sub _buscar_rec {
    my ($nodo, $codigo) = @_;
    return undef unless defined $nodo;

    if ($codigo eq $nodo->get_data()->get_codigo()) {
        return $nodo->get_data();
    }
    elsif ($codigo lt $nodo->get_data()->get_codigo()) {
        return _buscar_rec($nodo->get_left(), $codigo);
    }
    else {
        return _buscar_rec($nodo->get_right(), $codigo);
    }
}




sub _eliminar_rec {
    my ($nodo, $codigo) = @_;
    return undef unless defined $nodo;

    if ($codigo lt $nodo->get_data()->get_codigo()) {
        $nodo->set_left(_eliminar_rec($nodo->get_left(), $codigo));
    }
    elsif ($codigo gt $nodo->get_data()->get_codigo()) {
        $nodo->set_right(_eliminar_rec($nodo->get_right(), $codigo));
    }
    else {
        # nodo encontrado
        return $nodo->get_right() if !defined $nodo->get_left();
        return $nodo->get_left() if !defined $nodo->get_right();

        # reemplazo con minimo derecho
        my $min = _minimo($nodo->get_right());
        $nodo->set_data($min->get_data());
        $nodo->set_right(_eliminar_rec($nodo->get_right(), $min->get_data()->get_codigo()));
    }

    return $nodo;
}

sub _minimo {
    my ($nodo) = @_;
    while ($nodo->get_left()) {
        $nodo = $nodo->get_left();
    }
    return $nodo;
}

sub obtener_equipos_en_lista {
    my ($self) = @_;
    my @lista = ();
    _inorden_lista($self->{root}, \@lista);
    return \@lista;
}

sub _inorden_lista {
    my ($nodo, $lista_ref) = @_;
    return unless defined $nodo;

    _inorden_lista($nodo->get_left(), $lista_ref);
    push @$lista_ref, $nodo->get_data();
    _inorden_lista($nodo->get_right(), $lista_ref);
}

1;