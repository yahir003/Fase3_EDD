package grafo::graficar;

use strict;
use warnings;

# 🎨 Colores por departamento
my %COLOR_DEP = (
    'DEP-MED' => '#AED6F1',
    'DEP-CIR' => '#FAD7A0',
    'DEP-LAB' => '#F9E79F',
    'DEP-FAR' => '#A9DFBF',
    'SIN-DEP' => '#D5D8DC',
);

my $COLOR_DEFAULT = '#F2F3F4';

# ==========================================
# 📌 GRAFICAR GRAFO NORMAL (NO DIRIGIDO)
# ==========================================
sub graficar_grafo {
    my ($class, $grafo, $basename) = @_;

    my $dot_file = "reportes/$basename.dot";
    my $png_file = "reportes/$basename.png";

    mkdir "reportes" unless -d "reportes";

    open(my $fh, '>', $dot_file) or die "No se pudo crear $dot_file: $!";

    print $fh "graph G {\n";
    print $fh "    rankdir=LR;\n";
    print $fh "    node [shape=ellipse, style=filled, fontname=\"Arial\"];\n\n";

    if ($grafo->is_empty()) {
        print $fh "    vacio [label=\"GRAFO VACIO\", shape=box];\n";
    } else {

        # 🔹 NODOS
        foreach my $id ($grafo->get_todos_ids()) {
            my $nodo  = $grafo->get_nodo($id);
            my $dep   = $nodo->get_departamento();
            my $tipo  = $nodo->get_tipo();
            my $nombre = $nodo->get_nombre();

            my $color = $COLOR_DEP{$dep} // $COLOR_DEFAULT;
            my $safe  = _safe_id($id);

            my $label = "$id\\n$nombre\\n$dep | $tipo";

            print $fh "    $safe [label=\"$label\", fillcolor=\"$color\"];\n";
        }

        print $fh "\n";

        # 🔹 ARISTAS (sin duplicar)
        my %vistas;
        foreach my $a ($grafo->get_todos_ids()) {
            foreach my $b ($grafo->get_vecinos($a)) {

                my $key = join('-', sort($a, $b));
                next if $vistas{$key}++;

                my $na = _safe_id($a);
                my $nb = _safe_id($b);

                print $fh "    $na -- $nb;\n";
            }
        }
    }

    print $fh "}\n";
    close($fh);

    return _compilar($dot_file, $png_file);
}

# ==========================================
# 📌 GRAFICAR LISTA DE ADYACENCIA
# ==========================================
sub graficar_lista {
    my ($class, $grafo, $basename) = @_;

    my $dot_file = "reportes/${basename}_lista.dot";
    my $png_file = "reportes/${basename}_lista.png";

    mkdir "reportes" unless -d "reportes";

    open(my $fh, '>', $dot_file) or die "No se pudo crear $dot_file: $!";

    print $fh "digraph G {\n";
    print $fh "    rankdir=LR;\n";
    print $fh "    node [shape=record, style=filled];\n\n";

    if ($grafo->is_empty()) {
        print $fh "    vacio [label=\"GRAFO VACIO\"];\n";
    } else {

        foreach my $id ($grafo->get_todos_ids()) {
            my $nodo = $grafo->get_nodo($id);
            my $dep  = $nodo->get_departamento();
            my $color = $COLOR_DEP{$dep} // $COLOR_DEFAULT;

            my $safe = _safe_id($id);

            print $fh "    ${safe}_head [label=\"$id\", fillcolor=\"$color\"];\n";

            my @vecinos = $grafo->get_vecinos($id);

            if (@vecinos) {
                for my $i (0 .. $#vecinos) {
                    my $v = _safe_id($vecinos[$i]);
                    print $fh "    ${safe}_v$i [label=\"$vecinos[$i]\"];\n";
                }

                print $fh "    ${safe}_head -> ${safe}_v0;\n";

                for my $i (0 .. $#vecinos - 1) {
                    print $fh "    ${safe}_v$i -> ${safe}_v" . ($i+1) . ";\n";
                }
            } else {
                print $fh "    ${safe}_nil [label=\"NULL\"];\n";
                print $fh "    ${safe}_head -> ${safe}_nil;\n";
            }
        }
    }

    print $fh "}\n";
    close($fh);

    return _compilar($dot_file, $png_file);
}

# ==========================================
# 🔧 UTILIDADES
# ==========================================
sub _safe_id {
    my ($id) = @_;
    $id =~ s/[-.]/_/g;
    return $id;
}

sub _compilar {
    my ($dot, $png) = @_;

    my $cmd = "dot -Tpng \"$dot\" -o \"$png\"";
    system($cmd);

    if ($? == 0) {
        print "Imagen generada: $png\n";
        return 1;
    } else {
        print "Error al generar imagen\n";
        return 0;
    }
}

1;