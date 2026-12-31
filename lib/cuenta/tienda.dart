/// La versión de clientes cobra con Gumroad: un producto por plan. Cada compra entrega una clave, y la app la comprueba sola, sin servidor propio.
/// Los datos están en tienda.json y se compilan con --dart-define-from-file. Ninguno es secreto.
library;

/// Donde se reparten la app de clientes y su código.
const codigoClientes = 'https://github.com/cozierclaw5-debug/cis-ajedrez';

class Producto {
  const Producto(this.id, this.enlace);

  /// El «product_id» que Gumroad muestra en el bloque de la clave.
  final String id;

  /// La página donde se compra.
  final String enlace;
  bool get listo => id.isNotEmpty && enlace.startsWith('https://');
}

class Tienda {
  const Tienda({required this.plata, required this.oro, this.api = 'https://api.gumroad.com/v2'});
  final Producto plata, oro;

  /// Las pruebas la cambian por un servidor local.
  final String api;

  static const Tienda? deLaApp = bool.fromEnvironment('CIS_CLIENTES')
      ? Tienda(
          plata: Producto(String.fromEnvironment('CIS_PLATA_ID'), String.fromEnvironment('CIS_PLATA_ENLACE')),
          oro: Producto(String.fromEnvironment('CIS_ORO_ID'), String.fromEnvironment('CIS_ORO_ENLACE')),
        )
      : null;

  Map<String, Producto> get productos => {if (oro.listo) 'oro': oro, if (plata.listo) 'plata': plata};

  /// Ya se puede comprar.
  bool get abierta => productos.isNotEmpty;

  /// Recibos, tarjeta y cancelación: la biblioteca de compras de Gumroad.
  static final compras = Uri.parse('https://app.gumroad.com/library');
}
