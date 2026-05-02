package bst::graficar;

use strict;
use warnings;

sub graficar {
    my ($class, $arbol, $basename) = @_;

    my $dot_file = "reportes/$basename.dot";
    my $png_file = "reportes/$basename.png";

    if (!-d "reportes") {
        mkdir "reportes";
    }

    open(my $fh, '>', $dot_file) or die "No se pudo crear $dot_file";

    print $fh "digraph BST {\n";
    print $fh "    node [shape=circle, style=filled, fillcolor=\"#BBDEFB\"];\n\n";

    if (!defined($arbol->{root})) {
        print $fh "    vacio [label=\"BST VACIO\", shape=box];\n";
    } else {
        $class->_graficar_nodo($fh, $arbol->{root});
    }

    print $fh "}\n";
    close($fh);

    system("dot -Tpng $dot_file -o $png_file");
}

sub _graficar_nodo {
    my ($class, $fh, $nodo) = @_;
    return unless defined($nodo);

    my $equipo = $nodo->get_data();

    
    my $id = $equipo->get_codigo();

  
    my $label = "Codigo: " . $equipo->get_codigo() . "\\n"
              . "Nombre: " . $equipo->get_nombre() . "\\n"
              . "Fabricante: " . $equipo->get_fabricante() . "\\n"
              . "Precio: " . $equipo->get_precio_unitario() . "\\n"
              . "Cantidad: " . $equipo->get_cantidad() . "\\n"
              . "Fecha: " . $equipo->get_fecha_ingreso() . "\\n"
              . "Min: " . $equipo->get_nivel_minimo();


    print $fh "    \"$id\" [label=\"$label\"];\n";

    # IZQUIERDA
    if (defined($nodo->get_left())) {
        my $izq = $nodo->get_left()->get_data()->get_codigo();
        print $fh "    \"$id\" -> \"$izq\";\n";
        $class->_graficar_nodo($fh, $nodo->get_left());
    }

    # DERECHA
    if (defined($nodo->get_right())) {
        my $der = $nodo->get_right()->get_data()->get_codigo();
        print $fh "    \"$id\" -> \"$der\";\n";
        $class->_graficar_nodo($fh, $nodo->get_right());
    }
}

1;