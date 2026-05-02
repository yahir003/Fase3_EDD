package matriz::graficar_matriz;

use strict;
use warnings;

sub graficar {
    my ($class, $matriz, $nombre_archivo) = @_;

    my $datos = $matriz->obtener_datos();

    my $dot = "digraph Matriz {\n";
    $dot .= "rankdir=LR;\n";
    $dot .= "node [fontname=\"Arial\"];\n\n";

    # ===== CABECERAS DE COLUMNAS (FABRICANTES) =====
    my %fabricantes;

    foreach my $prov (keys %$datos) {
        foreach my $fab (keys %{$datos->{$prov}}) {
            $fabricantes{$fab} = 1;
        }
    }

    $dot .= "{ rank=same;";

    foreach my $fab (keys %fabricantes) {
        my $id = "F_" . _limpiar($fab);
        $dot .= "$id [label=\"$fab\", shape=box, style=filled, fillcolor=lightblue];\n";
    }

    $dot .= "}\n\n";

    # ===== FILAS (PROVEEDORES) =====
    foreach my $prov (keys %$datos) {

        my $prov_id = "P_" . _limpiar($prov);

        $dot .= "$prov_id [label=\"$prov\", shape=box, style=filled, fillcolor=lightgreen];\n";

        foreach my $fab (keys %{$datos->{$prov}}) {

            my $cantidad = $datos->{$prov}{$fab};
            next if $cantidad == 0;

            my $fab_id = "F_" . _limpiar($fab);
            my $val_id = "V_" . _limpiar($prov . "_" . $fab);

            # nodo valor
            $dot .= "$val_id [label=\"$cantidad\", shape=circle, style=filled, fillcolor=lightyellow];\n";

            # conexiones
            $dot .= "$prov_id -> $val_id;\n";
            $dot .= "$val_id -> $fab_id;\n";
        }

        $dot .= "\n";
    }

    $dot .= "}\n";

    # ===== GUARDAR =====
    open(my $fh, '>', "reportes/$nombre_archivo.dot") or die "No se pudo crear DOT";
    print $fh $dot;
    close($fh);

    # ===== GENERAR PNG =====
    system("dot -Tpng reportes/$nombre_archivo.dot -o reportes/$nombre_archivo.png");

    return "Reporte matriz generado: reportes/$nombre_archivo.png";
}

sub _limpiar {
    my ($texto) = @_;
    $texto =~ s/[^a-zA-Z0-9]/_/g;
    return $texto;
}

1;