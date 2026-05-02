package btree::ArbolB;

use strict;
use warnings;

use btree::NodoB;

use constant ORDEN => 4;
use constant MAX_CLAVES => 3;

sub new {
    my ($class) = @_;

    my $self = {
        raiz => undef,
    };

    bless $self, $class;
    return $self;
}

sub get_raiz {
    my ($self) = @_;
    return $self->{raiz};
}

sub esta_vacio {
    my ($self) = @_;
    return !defined($self->{raiz}) ? 1 : 0;
}

sub insertar {
    my ($self, $suministro) = @_;

    if (!defined($self->{raiz})) {
        my $nueva_raiz = btree::NodoB->new(1);
        $nueva_raiz->{claves}[0] = $suministro;
        $nueva_raiz->{total} = 1;
        $self->{raiz} = $nueva_raiz;
        return;
    }

    if ($self->{raiz}->{total} == MAX_CLAVES) {
        my $nueva_raiz = btree::NodoB->new(0);
        $nueva_raiz->{hijos}[0] = $self->{raiz};

        $self->_dividir_hijo($nueva_raiz, 0, $self->{raiz});

        my $i = 0;
        if ($suministro->get_codigo() gt $nueva_raiz->{claves}[0]->get_codigo()) {
            $i++;
        }

        $self->_insertar_no_lleno($nueva_raiz->{hijos}[$i], $suministro);
        $self->{raiz} = $nueva_raiz;
    } else {
        $self->_insertar_no_lleno($self->{raiz}, $suministro);
    }
}

sub _insertar_no_lleno {
    my ($self, $nodo, $suministro) = @_;

    my $i = $nodo->{total} - 1;

    if ($nodo->{es_hoja}) {
        while ($i >= 0 && $suministro->get_codigo() lt $nodo->{claves}[$i]->get_codigo()) {
            $nodo->{claves}[$i + 1] = $nodo->{claves}[$i];
            $i--;
        }

        if ($i >= 0 && $suministro->get_codigo() eq $nodo->{claves}[$i]->get_codigo()) {
            return;
        }

        $nodo->{claves}[$i + 1] = $suministro;
        $nodo->{total}++;
    } else {
        while ($i >= 0 && $suministro->get_codigo() lt $nodo->{claves}[$i]->get_codigo()) {
            $i--;
        }

        $i++;

        if (defined($nodo->{hijos}[$i]) && $nodo->{hijos}[$i]->{total} == MAX_CLAVES) {
            $self->_dividir_hijo($nodo, $i, $nodo->{hijos}[$i]);

            if ($suministro->get_codigo() gt $nodo->{claves}[$i]->get_codigo()) {
                $i++;
            }
        }

        $self->_insertar_no_lleno($nodo->{hijos}[$i], $suministro);
    }
}

sub _dividir_hijo {
    my ($self, $padre, $indice, $hijo_lleno) = @_;

    my $nuevo = btree::NodoB->new($hijo_lleno->{es_hoja});

    # orden 4 => subir la clave del medio (índice 1)
    my $clave_media = $hijo_lleno->{claves}[1];

    $nuevo->{claves}[0] = $hijo_lleno->{claves}[2];
    $nuevo->{total} = 1;

    if (!$hijo_lleno->{es_hoja}) {
        $nuevo->{hijos}[0] = $hijo_lleno->{hijos}[2];
        $nuevo->{hijos}[1] = $hijo_lleno->{hijos}[3];
    }

    $hijo_lleno->{total} = 1;

    for (my $j = $padre->{total}; $j >= $indice + 1; $j--) {
        $padre->{hijos}[$j + 1] = $padre->{hijos}[$j];
    }

    $padre->{hijos}[$indice + 1] = $nuevo;

    for (my $j = $padre->{total} - 1; $j >= $indice; $j--) {
        $padre->{claves}[$j + 1] = $padre->{claves}[$j];
    }

    $padre->{claves}[$indice] = $clave_media;
    $padre->{total}++;
}

sub buscar {
    my ($self, $codigo) = @_;
    return undef unless defined($self->{raiz});
    return $self->_buscar_rec($self->{raiz}, $codigo);
}

sub _buscar_rec {
    my ($self, $nodo, $codigo) = @_;

    my $i = 0;

    while ($i < $nodo->{total} && $codigo gt $nodo->{claves}[$i]->get_codigo()) {
        $i++;
    }

    if ($i < $nodo->{total} && $codigo eq $nodo->{claves}[$i]->get_codigo()) {
        return $nodo->{claves}[$i];
    }

    return undef if $nodo->{es_hoja};

    return $self->_buscar_rec($nodo->{hijos}[$i], $codigo);
}

sub inorden_texto {
    my ($self) = @_;
    my $texto = "";

    return $texto unless defined($self->{raiz});

    $self->_inorden_rec($self->{raiz}, \$texto);
    return $texto;
}

sub _inorden_rec {
    my ($self, $nodo, $texto_ref) = @_;

    for (my $i = 0; $i < $nodo->{total}; $i++) {
        if (!$nodo->{es_hoja}) {
            $self->_inorden_rec($nodo->{hijos}[$i], $texto_ref);
        }

        $$texto_ref .= $nodo->{claves}[$i]->to_string() . "\n";
    }

    if (!$nodo->{es_hoja}) {
        $self->_inorden_rec($nodo->{hijos}[$nodo->{total}], $texto_ref);
    }
}

sub imprimir_estructura {
    my ($self) = @_;

    if (!defined($self->{raiz})) {
        print "(arbol B vacio)\n";
        return;
    }

    $self->_imprimir_rec($self->{raiz}, 0);
}

sub _imprimir_rec {
    my ($self, $nodo, $nivel) = @_;

    my $indent = "    " x $nivel;
    print $indent . "[";

    for (my $i = 0; $i < $nodo->{total}; $i++) {
        print $nodo->{claves}[$i]->get_codigo();
        print " | " if $i < $nodo->{total} - 1;
    }

    print "]\n";

    if (!$nodo->{es_hoja}) {
        for (my $i = 0; $i <= $nodo->{total}; $i++) {
            $self->_imprimir_rec($nodo->{hijos}[$i], $nivel + 1) if defined($nodo->{hijos}[$i]);
        }
    }
}

sub _inorden {
    my ($nodo, $texto_ref) = @_;
    return unless defined $nodo;

    my $n = scalar @{$nodo->{claves}};

    for (my $i = 0; $i < $n; $i++) {
        _inorden($nodo->{hijos}->[$i], $texto_ref) if defined $nodo->{hijos}->[$i];

        $$texto_ref .= $nodo->{claves}->[$i]->to_string() . "\n";
    }

    _inorden($nodo->{hijos}->[$n], $texto_ref) if defined $nodo->{hijos}->[$n];
}

sub obtener_en_lista {
    my ($self) = @_;
    my @lista = ();
    _inorden_lista($self->{raiz}, \@lista);
    return \@lista;
}

sub _inorden_lista {
    my ($nodo, $lista_ref) = @_;
    return unless defined $nodo;

    for (my $i = 0; $i < $nodo->{total}; $i++) {
        _inorden_lista($nodo->{hijos}[$i], $lista_ref) if defined $nodo->{hijos}[$i];
        push @$lista_ref, $nodo->{claves}[$i];
    }

    _inorden_lista($nodo->{hijos}[$nodo->{total}], $lista_ref)
        if defined $nodo->{hijos}[$nodo->{total}];
}
sub eliminar {
    my ($self, $codigo) = @_;

    return 0 unless defined $self->{raiz};

    my $lista = $self->obtener_en_lista();

    $self->{raiz} = undef;

    my $encontrado = 0;

    foreach my $item (@$lista) {
        if ($item->get_codigo() ne $codigo) {
            $self->insertar($item);
        } else {
            $encontrado = 1;
        }
    }

    return $encontrado;
}
1;