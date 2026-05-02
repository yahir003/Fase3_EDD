package grafo::Grafo;

use strict;
use warnings;

use grafo::nodo;

sub new {
    my ($class) = @_;

    my $self = {
        nodos => {},        # id -> nodo
        adyacencia => {},   # id -> [vecinos]
    };

    bless $self, $class;
    return $self;
}

# =============================
# CREAR USUARIO
# =============================
sub agregar_usuario {
    my ($self, $id, $nombre, $dep, $tipo) = @_;

    return if exists $self->{nodos}{$id};

    my $nodo = grafo::nodo->new($id, $nombre, $dep, $tipo);

    $self->{nodos}{$id} = $nodo;
    $self->{adyacencia}{$id} = [];
}

# =============================
# AGREGAR COLABORACION
# =============================
sub agregar_colaboracion {
    my ($self, $id1, $id2) = @_;

    return if $id1 eq $id2;
    return unless exists $self->{nodos}{$id1};
    return unless exists $self->{nodos}{$id2};

    # evitar duplicados
    push @{$self->{adyacencia}{$id1}}, $id2
        unless grep { $_ eq $id2 } @{$self->{adyacencia}{$id1}};

    push @{$self->{adyacencia}{$id2}}, $id1
        unless grep { $_ eq $id1 } @{$self->{adyacencia}{$id2}};
}

# =============================
# GETTERS
# =============================
sub get_nodo {
    my ($self, $id) = @_;
    return $self->{nodos}{$id};
}

sub get_vecinos {
    my ($self, $id) = @_;
    return @{$self->{adyacencia}{$id} // []};
}

sub get_todos_ids {
    my ($self) = @_;
    return keys %{$self->{nodos}};
}

sub grado {
    my ($self, $id) = @_;
    return scalar @{$self->{adyacencia}{$id} // []};
}

sub is_empty {
    my ($self) = @_;
    return scalar(keys %{$self->{nodos}}) == 0;
}

# =============================
# BFS (SUGERENCIAS)
# =============================
sub sugerencias {
    my ($self, $id) = @_;

    return {} unless exists $self->{nodos}{$id};

    my %visitado;
    my %contador;

    my @cola = ($id);
    $visitado{$id} = 1;

    while (@cola) {
        my $actual = shift @cola;

        foreach my $vecino ($self->get_vecinos($actual)) {

            if (!$visitado{$vecino}) {
                $visitado{$vecino} = 1;
                push @cola, $vecino;
            }

            foreach my $vecino2 ($self->get_vecinos($vecino)) {
                next if $vecino2 eq $id;

                # evitar colaboradores directos
                next if grep { $_ eq $vecino2 } $self->get_vecinos($id);

                $contador{$vecino2}++;
            }
        }
    }

    # 🔥 ORDENAR (LO QUE TE FALTABA)
    my @ordenado = sort { $contador{$b} <=> $contador{$a} } keys %contador;

    my %ordenado_hash;
    foreach my $k (@ordenado) {
        $ordenado_hash{$k} = $contador{$k};
    }

    return \%ordenado_hash;
}

# =============================
# TEXTO DEBUG
# =============================
sub mostrar {
    my ($self) = @_;

    my $texto = "=== GRAFO ===\n";

    for my $id ($self->get_todos_ids()) {
        my @vecinos = $self->get_vecinos($id);
        $texto .= "$id -> [" . join(", ", @vecinos) . "]\n";
    }

    return $texto;
}

1;