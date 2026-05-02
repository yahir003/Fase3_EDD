use strict;
use warnings;
use lib '.';

use Mojolicious::Lite;
use JSON::PP;

use grafo::Grafo;
use grafo::graficar;

# =========================
# CORS
# =========================
hook before_dispatch => sub {
    my $c = shift;

    $c->res->headers->header('Access-Control-Allow-Origin'  => '*');
    $c->res->headers->header('Access-Control-Allow-Methods' => 'GET, POST, OPTIONS');
    $c->res->headers->header('Access-Control-Allow-Headers' => 'Content-Type');
};

options '/*' => sub {
    my $c = shift;
    $c->render(text => '');
};

# =========================
# SALUDO
# =========================
get '/' => sub {
    my $c = shift;
    $c->render(json => { mensaje => "API MedTrack funcionando" });
};

# =========================
# ANALIZAR (CARGA MASIVA)
# =========================
post '/analizar' => sub {
    my $c = shift;

    my $data = $c->req->json;
    return $c->render(json => { error => "No JSON" }) unless $data;

    require avl::AVL;
    require bst::BST;
    require btree::ArbolB;
    require listas::ListaDobleMedicamentos;
    require listas::ListaCircularDobleProveedores;
    require matriz::matriz;

    my $avl = avl::AVL->new();
    my $bst = bst::BST->new();
    my $bt  = btree::ArbolB->new();
    my $med = listas::ListaDobleMedicamentos->new();
    my $prov= listas::ListaCircularDobleProveedores->new();
    my $mat = matriz::matriz->new();

    my $grafo = grafo::Grafo->new();

    # guardar JSON
    open(my $fh, '>', "temp.json");
    print $fh encode_json($data);
    close($fh);

    # cargas
    require carga::CargaUsuarios;
    require carga::CargaInventario;
    require carga::CargaSuministros;
    require carga::CargaRelaciones;

    my $r1 = carga::CargaUsuarios->new()
        ->cargar_desde_json("temp.json", $avl, $mat);

    my $r2 = carga::CargaInventario
        ->cargar_desde_json("temp.json", $bst, $med, $prov, $mat);

    my $r3 = carga::CargaSuministros->new()
        ->cargar_desde_json("temp.json", $bt, $mat);

    # 🔥 LLENAR GRAFO DESDE USUARIOS
    if ($data->{usuarios}) {
        foreach my $u (@{$data->{usuarios}}) {
            $grafo->agregar_usuario(
                $u->{numero_colegio},
                $u->{nombre_completo},
                $u->{departamento},
                $u->{tipo_usuario}
            );
        }
    }

    # 🔥 CARGAR RELACIONES
    my $r4 = carga::CargaRelaciones->new()
        ->cargar_desde_json("temp.json", $grafo);

    # 🔥 GENERAR REPORTE
    grafo::graficar->graficar_grafo($grafo, "grafo_colaboracion");

    $c->render(json => {
        usuarios    => $r1,
        inventario  => $r2,
        suministros => $r3,
        relaciones  => $r4
    });
};

# =========================
# SUGERENCIAS BFS
# =========================
post '/sugerencias' => sub {
    my $c = shift;

    my $data = $c->req->json;
    my $id = $data->{id};

    my $grafo = grafo::Grafo->new();

    # ejemplo (luego lo conectas con AVL real)
    $grafo->agregar_usuario("A","Juan","DEP-MED","TIPO-01");
    $grafo->agregar_usuario("B","Luis","DEP-CIR","TIPO-02");
    $grafo->agregar_usuario("C","Ana","DEP-LAB","TIPO-04");

    $grafo->agregar_colaboracion("A","B");
    $grafo->agregar_colaboracion("B","C");

    my $sug = $grafo->sugerencias($id);

    $c->render(json => $sug);
};

app->start;