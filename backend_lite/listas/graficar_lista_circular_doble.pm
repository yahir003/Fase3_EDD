package listas::graficar_lista_circular_doble;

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

    print $fh "digraph ListaCircularDoble {\n";
    print $fh "    rankdir=LR;\n";
    print $fh "    node [\n";
    print $fh "        shape=record,\n";
    print $fh "        style=filled,\n";
    print $fh "        fillcolor=\"#FFE082\",\n";
    print $fh "        fontname=\"Arial\"\n";
    print $fh "    ];\n\n";

    if ($lista->is_empty()) {
        print $fh "    empty [label=\"LISTA CIRCULAR VACIA\", shape=box];\n";
    } else {
        $class->_generar_nodos($fh, $lista->{cabeza}, $lista->{cabeza});
        $class->_generar_aristas($fh, $lista->{cabeza}, $lista->{cabeza});
    }

    print $fh "}\n";
    close($fh);

    my $comando = "dot -Tpng \"$dot_file\" -o \"$png_file\"";
    system($comando);

    if ($? == 0) {
        print "Imagen generada correctamente: $png_file\n";
    } else {
        print "Error al generar la imagen de la lista circular doble.\n";
    }
}

sub _generar_nodos {
    my ($class, $fh, $actual, $inicio) = @_;
    return if !defined($actual);

    my $proveedor = $actual->get_data();
    my $nit = $proveedor->get_nit();
    my $nombre = $proveedor->get_nombre();
    my $factura = $proveedor->get_numero_factura();

    my $id = _limpiar_id($nit);
    my $label = "{<ant> | $nit\\n$nombre\\nFac: $factura | <sig>}";

    print $fh "    $id [label=\"$label\"];\n";

    my $siguiente = $actual->get_siguiente();
    return if !defined($siguiente);
    return if $siguiente == $inicio;

    $class->_generar_nodos($fh, $siguiente, $inicio);
}

sub _generar_aristas {
    my ($class, $fh, $actual, $inicio) = @_;
    return if !defined($actual);

    my $siguiente = $actual->get_siguiente();
    my $anterior  = $actual->get_anterior();

    my $id_actual = _limpiar_id($actual->get_data()->get_nit());

    if (defined($siguiente)) {
        my $id_sig = _limpiar_id($siguiente->get_data()->get_nit());
        print $fh "    $id_actual:sig -> $id_sig:ant;\n";
    }

    if (defined($anterior)) {
        my $id_ant = _limpiar_id($anterior->get_data()->get_nit());
        print $fh "    $id_actual:ant -> $id_ant:sig;\n";
    }

    my $sig = $actual->get_siguiente();
    return if !defined($sig);
    return if $sig == $inicio;

    $class->_generar_aristas($fh, $sig, $inicio);
}

sub _limpiar_id {
    my ($texto) = @_;
    $texto =~ s/[^A-Za-z0-9_]/_/g;
    return "n_" . $texto;
}

1;