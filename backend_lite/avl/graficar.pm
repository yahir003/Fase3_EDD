package avl::graficar;

use strict;
use warnings;

sub graficar {
    my ($class, $arbol, $basename) = @_;

    my $dot_file = "reportes/$basename.dot";
    my $png_file = "reportes/$basename.png";

    if (!-d "reportes") {
        mkdir "reportes" or die "No se pudo crear carpeta reportes";
    }

    open(my $fh, '>', $dot_file) or die "No se pudo crear dot";

    print $fh "digraph AVL {\n";
    print $fh "    rankdir=TB;\n";
    print $fh "    node [\n";
    print $fh "        shape=box,\n";
    print $fh "        style=filled,\n";
    print $fh "        fillcolor=\"#90CAF9\",\n";
    print $fh "        fontname=\"Arial\"\n";
    print $fh "    ];\n\n";

    if (!defined($arbol->{root})) {
        print $fh "    empty [label=\"ARBOL VACIO\"];\n";
    } else {
        $class->_nodos($fh, $arbol->{root});
        $class->_aristas($fh, $arbol->{root});
    }

    print $fh "}\n";
    close($fh);

    system("dot -Tpng \"$dot_file\" -o \"$png_file\"");

    print "AVL graficado en: $png_file\n";
}

sub _nodos {
    my ($class, $fh, $nodo) = @_;
    return if !defined($nodo);

    my $usuario = $nodo->get_data();
    my $id = _limpiar($usuario->get_colegiado());

    my $label = $usuario->get_colegiado() . "\\nH=" . $nodo->get_height();

    print $fh "    $id [label=\"$label\"];\n";

    $class->_nodos($fh, $nodo->get_left());
    $class->_nodos($fh, $nodo->get_right());
}

sub _aristas {
    my ($class, $fh, $nodo) = @_;
    return if !defined($nodo);

    my $padre = _limpiar($nodo->get_data()->get_colegiado());

    if (defined($nodo->get_left())) {
        my $izq = _limpiar($nodo->get_left()->get_data()->get_colegiado());
        print $fh "    $padre -> $izq;\n";
        $class->_aristas($fh, $nodo->get_left());
    }

    if (defined($nodo->get_right())) {
        my $der = _limpiar($nodo->get_right()->get_data()->get_colegiado());
        print $fh "    $padre -> $der;\n";
        $class->_aristas($fh, $nodo->get_right());
    }
}

sub _limpiar {
    my ($txt) = @_;
    $txt =~ s/[^A-Za-z0-9]/_/g;
    return "n_" . $txt;
}

1;