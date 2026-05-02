package carga::CargaRelaciones;

use strict;
use warnings;
use JSON::PP;

sub new {
    my ($class) = @_;
    return bless {}, $class;
}

sub cargar_desde_json {
    my ($self, $ruta, $grafo) = @_;

    open(my $fh, '<', $ruta) or die "No se pudo abrir JSON";
    local $/;
    my $json = <$fh>;
    close($fh);

    my $data = decode_json($json);

    my $relaciones = $data->{relaciones} // [];

    my $insertadas = 0;
    my $ignoradas  = 0;

    foreach my $rel (@$relaciones) {

        my $sol = $rel->{solicitante};
        my $rec = $rel->{receptor};
        my $estado = $rel->{estado};

        if ($estado eq "ACTIVA") {
            $grafo->agregar_colaboracion($sol, $rec);
            $insertadas++;
        } else {
            $ignoradas++;
        }
    }

    return {
        insertadas => $insertadas,
        ignoradas  => $ignoradas
    };
}

1;