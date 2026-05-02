package carga::CargaUsuarios;

use strict;
use warnings;
use JSON::PP;
use Encode qw(decode);
use modelo::usuario;

sub new {
    my ($class) = @_;
    my $self = {};
    bless $self, $class;
    return $self;
}

sub cargar_desde_json {
    my ($self, $ruta, $arbol_avl, $matriz) = @_;

    return "No se proporciono ruta" unless defined($ruta);
    return "No se proporciono AVL" unless defined($arbol_avl);
    return "No se proporciono matriz" unless defined($matriz);

    if (!-e $ruta) {
        return "El archivo no existe";
    }

    open(my $fh, '<:raw', $ruta) or return "No se pudo abrir el archivo";

    local $/;
    my $contenido = <$fh>;
    close($fh);

    my $texto;
    eval {
        $texto = decode('UTF-8', $contenido, 1);
    };
    if ($@) {
        $texto = decode('cp1252', $contenido);
    }

    my $json = JSON::PP->new->utf8(0);
my $datos;
eval {
    $datos = $json->decode($texto);
};

if ($@) {
    return "JSON invalido: $@";
}
    

    if (!exists $datos->{usuarios} || ref($datos->{usuarios}) ne 'ARRAY') {
        return "El JSON debe tener una clave 'usuarios'";
    }

    my $cantidad = 0;
    my $rechazados = 0;

    foreach my $item (@{$datos->{usuarios}}) {
        next unless defined($item);
        next unless ref($item) eq 'HASH';

        if (
            !exists $item->{numero_colegio} ||
            !exists $item->{nombre_completo} ||
            !exists $item->{tipo_usuario} ||
            !exists $item->{departamento} ||
            !exists $item->{contrasena}
        ) {
            $rechazados++;
            next;
        }

        if (!defined($item->{contrasena}) || $item->{contrasena} eq "") {
            $rechazados++;
            next;
        }

        if ($item->{tipo_usuario} !~ /^TIPO-0[1-5]$/) {
            $rechazados++;
            next;
        }

        my $colegiado    = $item->{numero_colegio};
        my $nombre       = $item->{nombre_completo};
        my $password     = $item->{contrasena};
        my $tipo         = $item->{tipo_usuario};
        my $departamento = $item->{departamento};
        my $especialidad = defined($item->{especialidad}) ? $item->{especialidad} : "";

        if ($arbol_avl->existe_colegiado($colegiado)) {
            $rechazados++;
            next;
        }

        my $usuario = modelo::usuario->new(
            $colegiado,
            $nombre,
            $password,
            $tipo,
            $especialidad,
            $departamento
        );

       my $antes = $arbol_avl->get_size();

$arbol_avl->insertar($usuario);

my $despues = $arbol_avl->get_size();

if ($despues > $antes) {
    $cantidad++;
}

$matriz->insertar(
    $usuario->get_departamento(),
    "USUARIO",
    $usuario
);

        
    }

    return "Usuarios cargados: $cantidad | Rechazados: $rechazados";
}

1;