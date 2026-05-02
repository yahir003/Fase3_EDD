package listas::graficar_lista_doble;

use strict;
use warnings;

sub graficar {
    my ($class, $lista, $basename) = @_;

    my $dot_file = "reportes/$basename.dot";
    my $png_file = "reportes/$basename.png";

    if (!-d "reportes") {
        mkdir "reportes" or die "No se pudo crear la carpeta reportes: $!";
    }

    open(my $fh, '>', $dot_file) or die "No se pudo crear $dot_file: $!";

    print $fh "digraph ListaDoble {\n";
    print $fh "    rankdir=LR;\n";
    print $fh "    node [\n";
    print $fh "        shape=record,\n";
    print $fh "        style=filled,\n";
    print $fh "        fillcolor=\"#C8E6C9\",\n";
    print $fh "        fontname=\"Arial\"\n";
    print $fh "    ];\n\n";

    if ($lista->is_empty()) {
        print $fh "    empty [label=\"LISTA VACIA\", shape=box];\n";
    } else {
        $class->_generar_nodos($fh, $lista->{cabeza});
        $class->_generar_aristas($fh, $lista->{cabeza});
    }

    print $fh "}\n";
    close($fh);

    my $comando = "dot -Tpng \"$dot_file\" -o \"$png_file\"";
    system($comando);

    if ($? == 0) {
        print "Imagen generada correctamente: $png_file\n";
    } else {
        print "Error al generar la imagen de la lista doble.\n";
    }
}

sub _generar_nodos {
    my ($class, $fh, $actual) = @_;

    return if !defined($actual);

    my $medicamento = $actual->get_data();
    my $codigo = $medicamento->get_codigo();
    my $nombre = $medicamento->get_nombre();
    my $cantidad = $medicamento->get_cantidad();

    my $id = _limpiar_id($codigo);

    my $label = "{<ant> | $codigo\\n$nombre\\nCant: $cantidad | <sig>}";

    print $fh "    $id [label=\"$label\"];\n";

    $class->_generar_nodos($fh, $actual->get_siguiente());
}

sub _generar_aristas {
    my ($class, $fh, $actual) = @_;

    return if !defined($actual);

    my $siguiente = $actual->get_siguiente();

    if (defined($siguiente)) {
        my $id_actual = _limpiar_id($actual->get_data()->get_codigo());
        my $id_sig    = _limpiar_id($siguiente->get_data()->get_codigo());

        print $fh "    $id_actual:sig -> $id_sig:ant;\n";
        print $fh "    $id_sig:ant -> $id_actual:sig;\n";
    }

    $class->_generar_aristas($fh, $siguiente);
}

sub _limpiar_id {
    my ($texto) = @_;
    $texto =~ s/[^A-Za-z0-9_]/_/g;
    return "n_" . $texto;
}

1;