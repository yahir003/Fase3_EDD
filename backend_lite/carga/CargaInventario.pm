package carga::CargaInventario;

use strict;
use warnings;
use JSON::PP qw(decode_json);
use POSIX qw(setlocale LC_NUMERIC);

use modelo::EquipoMedico;
use modelo::Medicamento;
use modelo::Proveedor;

sub cargar_desde_json {
    my ($class, $ruta_archivo, $arbol_bst, $lista_medicamentos, $lista_proveedores, $matriz) = @_;

    return "No se proporciono ruta del archivo" unless defined $ruta_archivo;
    return "No se proporciono el arbol BST" unless defined $arbol_bst;
    return "No se proporciono la lista de medicamentos" unless defined $lista_medicamentos;
    return "No se proporciono la lista de proveedores" unless defined $lista_proveedores;
    return "No se proporciono la matriz" unless defined $matriz;

    return "El archivo no existe" unless -e $ruta_archivo;

    open(my $archivo, '<', $ruta_archivo) or return "No se pudo abrir el archivo";
    local $/ = undef;
    my $texto = <$archivo>;
    close($archivo);

    setlocale(LC_NUMERIC, "C");

    my $datos;
    eval {
        $datos = decode_json($texto);
    };

    return "JSON invalido: $@" if $@;

    my $proveedores_cargados = 0;
    my $equipos_cargados = 0;
    my $medicamentos_cargados = 0;
    my $rechazados = 0;

    my $detalle = "";

    foreach my $proveedor (@{$datos->{proveedor}}) {

        my $nombre_proveedor = $proveedor->{nombre};

        my $proveedor_obj = modelo::Proveedor->new($nombre_proveedor);
        $lista_proveedores->insertar_final($proveedor_obj);
        $proveedores_cargados++;

        foreach my $item (@{$proveedor->{entrega}}) {

      # =========================
# ===== EQUIPO ============
# =========================
if ($item->{tipo} eq 'EQUIPO') {

    my $codigo   = $item->{codigo};
    my $nombre   = $item->{nombre};
    my $cantidad = $item->{cantidad};

    # valores opcionales
    my $fabricante      = $item->{fabricante} // "N/A";
    my $precio_unitario = $item->{precio_unitario} // 0;
    my $fecha_ingreso   = $item->{fecha_ingreso} // "N/A";
    my $nivel_minimo    = $item->{nivel_minimo} // 0;

    if (!defined($codigo) || !defined($nombre) || !defined($cantidad)) {
        $rechazados++;
        next;
    }

    my $equipo = modelo::EquipoMedico->new(
    $codigo,
    $nombre,
    $item->{fabricante} // "N/A",
    $item->{precio_unitario} // 0,
    $cantidad,
    $item->{fecha_ingreso} // "N/A",
    $item->{nivel_minimo} // 0
);

    $arbol_bst->insertar($equipo);
    $equipos_cargados++;

    $detalle .= "Equipo cargado: $codigo\n";
}

            # =========================
            # ===== MEDICAMENTO ======
            # =========================
            elsif ($item->{tipo} eq 'MEDICAMENTO') {

                my $codigo            = $item->{codigo};
                my $nombre            = $item->{nombre};
                my $fabricante        = $item->{fabricante};
                my $precio_unitario   = $item->{precio_unitario};
                my $cantidad          = $item->{cantidad};
                my $fecha_vencimiento = $item->{fecha_vencimiento};
                my $nivel_minimo      = $item->{nivel_minimo};

                $detalle .= "Procesando MEDICAMENTO: " . (defined $codigo ? $codigo : "sin codigo") . "\n";

                if (
                    !defined($codigo) || $codigo eq '' ||
                    !defined($nombre) || $nombre eq '' ||
                    !defined($fabricante) || $fabricante eq '' ||
                    !defined($precio_unitario) ||
                    !defined($cantidad) ||
                    !defined($fecha_vencimiento) || $fecha_vencimiento eq '' ||
                    !defined($nivel_minimo)
                ) {
                    $detalle .= " -> Rechazado (campos invalidos)\n";
                    $rechazados++;
                    next;
                }

                $precio_unitario += 0;
                $cantidad += 0;
                $nivel_minimo += 0;

                if ($precio_unitario <= 0 || $cantidad < 0 || $nivel_minimo < 0) {
                    $detalle .= " -> Rechazado (valores invalidos)\n";
                    $rechazados++;
                    next;
                }

                my $medicamento = modelo::Medicamento->new(
                    $codigo,
                    $nombre,
                    $fabricante,
                    $precio_unitario,
                    $cantidad,
                    $fecha_vencimiento,
                    $nivel_minimo
                );

                $lista_medicamentos->insertar_final($medicamento);
                $medicamentos_cargados++;

                # 🔥 MATRIZ CORRECTA (PROVEEDOR vs FABRICANTE)
                $matriz->insertar(
                    $nombre_proveedor,
                    $fabricante,
                    $cantidad
                );

                $detalle .= " -> Cargado correctamente\n";
            }
        }

        $detalle .= "\n";
    }

    return "Proveedores: $proveedores_cargados | Equipos: $equipos_cargados | Medicamentos: $medicamentos_cargados | Rechazados: $rechazados\n\n$detalle";
}

1;