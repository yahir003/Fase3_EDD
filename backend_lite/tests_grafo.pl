use strict;
use warnings;

use lib '.';   # importante para que encuentre tus paquetes

use grafo::Grafo;

my $g = grafo::Grafo->new();

$g->agregar_usuario("A", "Juan", "DEP-MED", "TIPO-01");
$g->agregar_usuario("B", "Luis", "DEP-CIR", "TIPO-02");
$g->agregar_usuario("C", "Ana", "DEP-LAB", "TIPO-04");

$g->agregar_colaboracion("A", "B");
$g->agregar_colaboracion("B", "C");

print $g->mostrar();

my $sug = $g->sugerencias("A");

foreach my $k (keys %$sug) {
    print "Sugerido: $k ($sug->{$k})\n";
}