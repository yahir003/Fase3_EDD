package carga::CargaSuministros;

use strict;
use warnings;
use JSON::PP qw(decode_json);
use Scalar::Util qw(looks_like_number);
use POSIX qw(setlocale LC_NUMERIC);
use modelo::suministro;

sub new {
    my ($class) = @_;
    my $self = {};
    bless $self, $class;
    return $self;
}

sub cargar_desde_json {
    my ($self, $ruta, $arbol_b, $matriz) = @_;

    return "No se proporciono ruta" unless defined($ruta);
    return "No se proporciono Arbol B" unless defined($arbol_b);
    return "No se proporciono matriz" unless defined($matriz);

    if (!-e $ruta) {
        return "El archivo no existe";
    }

    open(my $fh, '<', $ruta) or return "No se pudo abrir el archivo";
    local $/;
    my $texto = <$fh>;
    close($fh);

    # Fuerza punto decimal normal aunque la sesion use otro locale
    setlocale(LC_NUMERIC, "C");

    my $datos;
    eval {
        $datos = decode_json($texto);
    };

    if ($@) {
        return "JSON invalido: $@";
    }

    if (!exists $datos->{proveedor} || ref($datos->{proveedor}) ne 'ARRAY') {
        return "El JSON debe tener una clave 'proveedor'";
    }

    my $cargados   = 0;
    my $rechazados = 0;
    my $detalle    = "";

    $detalle .= "MODULO USADO: " . __FILE__ . "\n";
    $detalle .= "RUTA USADA: $ruta\n\n";

    foreach my $proveedor (@{$datos->{proveedor}}) {
        next unless defined($proveedor);
        next unless ref($proveedor) eq 'HASH';
        next unless exists $proveedor->{entrega};
        next unless ref($proveedor->{entrega}) eq 'ARRAY';

        my $nombre_proveedor = exists $proveedor->{nombre} ? $proveedor->{nombre} : "";

        foreach my $item (@{$proveedor->{entrega}}) {
            next unless defined($item);
            next unless ref($item) eq 'HASH';
            next unless exists $item->{tipo};
            next unless $item->{tipo} eq 'SUMINISTRO';

            my $codigo = exists $item->{codigo} ? $item->{codigo} : "(sin codigo)";
            $detalle .= "Procesando: $codigo\n";

            if (
                !exists $item->{codigo} ||
                !exists $item->{nombre} ||
                !exists $item->{precio_unitario} ||
                !exists $item->{cantidad}
            ) {
                $detalle .= " -> Rechazado: faltan campos obligatorios\n";
                $rechazados++;
                next;
            }

            my $nombre       = $item->{nombre};
            my $precio_raw   = $item->{precio_unitario};
            my $cantidad_raw = $item->{cantidad};
            my $fabricante   = exists $item->{fabricante} ? $item->{fabricante} : "";

            $detalle .= " -> nombre=$nombre | fabricante=$fabricante | precio_raw=$precio_raw | cantidad_raw=$cantidad_raw\n";

            if (!defined($codigo) || $codigo eq '') {
                $detalle .= " -> Rechazado: codigo vacio\n";
                $rechazados++;
                next;
            }

            if (!defined($nombre) || $nombre eq '') {
                $detalle .= " -> Rechazado: nombre vacio\n";
                $rechazados++;
                next;
            }

            if (!defined($fabricante) || $fabricante eq '') {
                $detalle .= " -> Rechazado: fabricante vacio\n";
                $rechazados++;
                next;
            }

            if (!looks_like_number($precio_raw) || !looks_like_number($cantidad_raw)) {
                $detalle .= " -> Rechazado: precio o cantidad no numericos\n";
                $rechazados++;
                next;
            }

            my $precio   = $precio_raw + 0;
            my $cantidad = $cantidad_raw + 0;

            if ($precio <= 0 || $cantidad <= 0) {
                $detalle .= " -> Rechazado: precio o cantidad invalidos (precio=$precio, cantidad=$cantidad)\n";
                $rechazados++;
                next;
            }

            my $existente = $arbol_b->buscar($codigo);
            if (defined($existente)) {
                $detalle .= " -> Rechazado: ya existe en el Arbol B\n";
                $rechazados++;
                next;
            }

            my $suministro = modelo::suministro->new(
                $codigo,
                $nombre,
                $cantidad,
                $precio,
                $nombre_proveedor
            );

          
            $detalle .= " -> Cargado correctamente\n";
            $cargados++;

        $arbol_b->insertar($suministro);

        $matriz->insertar(
    $nombre_proveedor,
    $fabricante,
    $cantidad
);
        }
    }

    return "Suministros cargados: $cargados | Rechazados: $rechazados\n\n$detalle";
}

1;