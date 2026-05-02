package avl::AVL;

use strict;
use warnings;

use avl::NodoAVL;

use constant Nodo => 'avl::NodoAVL';

sub new {
    my ($class) = @_;
    my $self = {
        root => undef,
        size => 0,
    };
    bless $self, $class;
    return $self;
}

sub get_root {
    my ($self) = @_;
    return $self->{root};
}

sub get_size {
    my ($self) = @_;
    return $self->{size};
}

sub is_empty {
    my ($self) = @_;
    return !defined($self->{root}) ? 1 : 0;
}

# ---------------- ALTURA ----------------

sub _get_height {
    my ($self, $nodo) = @_;
    return defined($nodo) ? $nodo->get_height() : 0;
}

sub _update_height {
    my ($self, $nodo) = @_;
    return unless defined($nodo);

    my $izq = $self->_get_height($nodo->get_left());
    my $der = $self->_get_height($nodo->get_right());

    $nodo->set_height(1 + ($izq > $der ? $izq : $der));
}

sub _get_balance {
    my ($self, $nodo) = @_;
    return 0 unless defined($nodo);

    return $self->_get_height($nodo->get_left()) - $self->_get_height($nodo->get_right());
}

# ---------------- ROTACIONES ----------------

sub _rotar_derecha {
    my ($self, $y) = @_;

    my $x = $y->get_left();
    my $t2 = $x->get_right();

    $x->set_right($y);
    $y->set_left($t2);

    $self->_update_height($y);
    $self->_update_height($x);

    return $x;
}

sub _rotar_izquierda {
    my ($self, $x) = @_;

    my $y = $x->get_right();
    my $t2 = $y->get_left();

    $y->set_left($x);
    $x->set_right($t2);

    $self->_update_height($x);
    $self->_update_height($y);

    return $y;
}

# ---------------- INSERTAR ----------------

sub insertar {
    my ($self, $usuario) = @_;

    my $insertado = 0;
    my $nueva_raiz;

    ($nueva_raiz, $insertado) = $self->_insertar($self->{root}, $usuario);
    $self->{root} = $nueva_raiz;

    if ($insertado) {
        $self->{size}++;
    }
}

sub _insertar {
    my ($self, $nodo, $usuario) = @_;

    if (!defined($nodo)) {
        return (Nodo->new($usuario), 1);
    }

    my $nuevo  = $usuario->get_colegiado();
    my $actual = $nodo->get_data()->get_colegiado();

    my $insertado = 0;

    if ($nuevo lt $actual) {
        my $izq;
        ($izq, $insertado) = $self->_insertar($nodo->get_left(), $usuario);
        $nodo->set_left($izq);
    }
    elsif ($nuevo gt $actual) {
        my $der;
        ($der, $insertado) = $self->_insertar($nodo->get_right(), $usuario);
        $nodo->set_right($der);
    }
    else {
        return ($nodo, 0);
    }

    $self->_update_height($nodo);
    my $balance = $self->_get_balance($nodo);

    if ($balance > 1 && $nuevo lt $nodo->get_left()->get_data()->get_colegiado()) {
        return ($self->_rotar_derecha($nodo), $insertado);
    }

    if ($balance < -1 && $nuevo gt $nodo->get_right()->get_data()->get_colegiado()) {
        return ($self->_rotar_izquierda($nodo), $insertado);
    }

    if ($balance > 1 && $nuevo gt $nodo->get_left()->get_data()->get_colegiado()) {
        $nodo->set_left($self->_rotar_izquierda($nodo->get_left()));
        return ($self->_rotar_derecha($nodo), $insertado);
    }

    if ($balance < -1 && $nuevo lt $nodo->get_right()->get_data()->get_colegiado()) {
        $nodo->set_right($self->_rotar_derecha($nodo->get_right()));
        return ($self->_rotar_izquierda($nodo), $insertado);
    }

    return ($nodo, $insertado);
}

# ---------------- BUSCAR ----------------


# ---------------- RECORRIDO TEXTO ----------------

sub inorden_texto {
    my ($self) = @_;

    my $texto = "";
    $self->_inorden_texto($self->{root}, \$texto);

    return $texto;
}

sub _inorden_texto {
    my ($self, $nodo, $texto_ref) = @_;
    return unless defined($nodo);

    $self->_inorden_texto($nodo->get_left(), $texto_ref);
    $$texto_ref .= $nodo->get_data()->to_string() . "\n";
    $self->_inorden_texto($nodo->get_right(), $texto_ref);
}

# ---------------- LISTA PARA TABLA ----------------

sub obtener_usuarios_en_lista {
    my ($self) = @_;

    my @usuarios;
    $self->_obtener_usuarios_en_lista_rec($self->{root}, \@usuarios);

    return \@usuarios;
}

sub _obtener_usuarios_en_lista_rec {
    my ($self, $nodo, $usuarios_ref) = @_;
    return unless defined($nodo);

    $self->_obtener_usuarios_en_lista_rec($nodo->get_left(), $usuarios_ref);
    push @{$usuarios_ref}, $nodo->get_data();
    $self->_obtener_usuarios_en_lista_rec($nodo->get_right(), $usuarios_ref);
}

# ---------------- VALIDACIÓN ----------------

sub existe_colegiado {
    my ($self, $colegiado) = @_;

    my $usuario = $self->buscar($colegiado);

    if (defined($usuario)) {
        return 1;
    }

    return 0;
}


sub postorden_texto {
    my ($self) = @_;
    my $texto = "";
    $self->_postorden_texto($self->{root}, \$texto);
    return $texto;
}

sub _postorden_texto {
    my ($self, $nodo, $texto_ref) = @_;
    return unless defined($nodo);

    $self->_postorden_texto($nodo->get_left(), $texto_ref);
    $self->_postorden_texto($nodo->get_right(), $texto_ref);
    
    $$texto_ref .= $nodo->get_data()->to_string() . "\n";
}

sub preorden_texto {
    my ($self) = @_;
    return "" unless defined $self->{root};
    return $self->_preorden_texto($self->{root});
}

sub _preorden_texto {
    my ($self, $nodo) = @_;
    return "" unless defined $nodo;

    return $nodo->get_data()->to_string() . "\n"
         . $self->_preorden_texto($nodo->get_left())
         . $self->_preorden_texto($nodo->get_right());
}


sub buscar_usuario {
    my ($self, $colegiado) = @_;
    return $self->_buscar($self->{root}, $colegiado);
}


sub eliminar {
    my ($self, $colegiado) = @_;

    $self->{root} = $self->_eliminar($self->{root}, $colegiado);

    # IMPORTANTE: actualizar tamaño si quieres controlarlo bien
}

sub _eliminar {
    my ($self, $nodo, $colegiado) = @_;
    return undef unless defined $nodo;

    if ($colegiado lt $nodo->get_data()->get_colegiado()) {
        $nodo->set_left($self->_eliminar($nodo->get_left(), $colegiado));
    }
    elsif ($colegiado gt $nodo->get_data()->get_colegiado()) {
        $nodo->set_right($self->_eliminar($nodo->get_right(), $colegiado));
    }
    else {
        if (!$nodo->get_left() && !$nodo->get_right()) {
            return undef;
        }

        if (!$nodo->get_left()) {
            return $nodo->get_right();
        }

        if (!$nodo->get_right()) {
            return $nodo->get_left();
        }

        my $min = $self->_minimo($nodo->get_right());
        $nodo->set_data($min->get_data());
        $nodo->set_right($self->_eliminar($nodo->get_right(), $min->get_data()->get_colegiado()));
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
sub buscar {
    my ($self, $colegiado) = @_;
    return $self->_buscar($self->{root}, $colegiado);
}

sub _buscar {
    my ($self, $nodo, $colegiado) = @_;

    return undef unless defined($nodo);

    my $actual = $nodo->get_data()->get_colegiado();

    if ($colegiado eq $actual) {
        return $nodo->get_data();
    }
    elsif ($colegiado lt $actual) {
        return $self->_buscar($nodo->get_left(), $colegiado);
    }
    else {
        return $self->_buscar($nodo->get_right(), $colegiado);
    }
}
1;