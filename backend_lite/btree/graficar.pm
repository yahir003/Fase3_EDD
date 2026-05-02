package btree::graficar;

use strict;
use warnings;

sub graficar {
    my ($class, $arbol, $basename) = @_;

    my $dot_file = "reportes/$basename.dot";
    my $png_file = "reportes/$basename.png";

    if (!-d "reportes") {
        mkdir "reportes" or die "No se pudo crear la carpeta reportes: $!";
    }

    open(my $fh, '>', $dot_file) or die "No se pudo crear $dot_file: $!";

    print $fh "digraph ArbolB {\n";
    print $fh "    rankdir=TB;\n";
    print $fh "    node [shape=record, style=filled, fillcolor=\"#C5E1A5\", fontname=\"Arial\"];\n\n";

    if (!defined($arbol->{raiz})) {
        print $fh "    vacio [label=\"ARBOL B VACIO\", shape=box];\n";
    } else {
        my $contador = 0;
        $class->_graficar_nodo($fh, $arbol->{raiz}, \$contador);
    }

    print $fh "}\n";
    close($fh);

    system("dot -Tpng \"$dot_file\" -o \"$png_file\"");
    print "Arbol B graficado en: $png_file\n";
}

sub _graficar_nodo {
    my ($class, $fh, $nodo, $contador_ref) = @_;
    return unless defined($nodo);

    my $id = "nodo_" . $$contador_ref;
    $$contador_ref++;

    my @partes;
    for (my $i = 0; $i < $nodo->{total}; $i++) {
        push @partes, $nodo->{claves}[$i]->get_codigo();
    }

    my $label = join(" | ", @partes);
    print $fh "    $id [label=\"$label\"];\n";

    if (!$nodo->{es_hoja}) {
        for (my $i = 0; $i <= $nodo->{total}; $i++) {
            if (defined($nodo->{hijos}[$i])) {
                my $hijo_id = $class->_graficar_nodo($fh, $nodo->{hijos}[$i], $contador_ref);
                print $fh "    $id -> $hijo_id;\n";
            }
        }
    }

    return $id;
}

1;