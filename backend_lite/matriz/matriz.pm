package matriz::matriz;

use strict;
use warnings;

sub new {
    my ($class) = @_;

    my $self = {
        datos => {}
    };

    bless $self, $class;
    return $self;
}

sub insertar {
    my ($self, $proveedor, $fabricante, $cantidad) = @_;

    return unless defined $proveedor;
    return unless defined $fabricante;
    return unless defined $cantidad;

    $self->{datos}{$proveedor} = {}
        unless exists $self->{datos}{$proveedor};

    $self->{datos}{$proveedor}{$fabricante} = 0
        unless exists $self->{datos}{$proveedor}{$fabricante};

    $self->{datos}{$proveedor}{$fabricante} += $cantidad;
}

sub mostrar {
    my ($self) = @_;

    my $texto = "=== MATRIZ DISPERSA (Proveedor vs Fabricante) ===\n\n";

    foreach my $prov (sort keys %{$self->{datos}}) {
        $texto .= "Proveedor: $prov\n";

        foreach my $fab (sort keys %{$self->{datos}{$prov}}) {
            my $cantidad = $self->{datos}{$prov}{$fab};
            $texto .= "   -> $fab : $cantidad\n";
        }

        $texto .= "\n";
    }

    return $texto;
}

sub obtener_datos {
    my ($self) = @_;
    return $self->{datos};
}

1;