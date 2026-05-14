import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/product_service.dart';
import '../models/product.dart'; // Ajusta la ruta según tu estructura

class ProductScreen extends StatefulWidget {
  @override
  _ProductScreenState createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ProductService service = ProductService();
  List<Product> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    setState(() => isLoading = true);
    final data = await service.getProducts();
    setState(() {
      // Mapeamos los datos dinámicos a tu clase Product
      products = data.map((json) => Product.fromJson(json)).toList();
      isLoading = false;
    });
  }

  void _logout() async {
    await Supabase.instance.client.auth.signOut();
  }

  // Diálogo reutilizable para Agregar o Editar
  void _showProductDialog({Product? product}) {
    final isEditing = product != null;
    final _nombreController = TextEditingController(text: product?.nombre ?? '');
    final _descController = TextEditingController(text: product?.descripcion ?? '');
    final _precioController = TextEditingController(text: product?.precio.toString() ?? '');
    final _stockController = TextEditingController(text: product?.stock.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Editar Producto' : 'Nuevo Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: _nombreController, decoration: InputDecoration(labelText: 'Nombre')),
                TextField(controller: _descController, decoration: InputDecoration(labelText: 'Descripción')),
                TextField(controller: _precioController, decoration: InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
                TextField(controller: _stockController, decoration: InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final nombre = _nombreController.text;
                final desc = _descController.text;
                final precio = double.tryParse(_precioController.text) ?? 0.0;
                final stock = int.tryParse(_stockController.text) ?? 0;

                if (isEditing) {
                  await service.updateProduct(product.id, nombre, desc, precio, stock);
                } else {
                  await service.addProduct(nombre, desc, precio, stock);
                }
                
                Navigator.pop(context);
                loadProducts(); // Recargar la lista
              },
              child: Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _deleteProduct(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar producto?'),
        content: Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      )
    );

    if (confirm == true) {
      await service.deleteProduct(id);
      loadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Productos"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Cerrar sesión',
          )
        ],
      ),
      body: isLoading 
        ? Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                title: Text(product.nombre),
                subtitle: Text("\$${product.precio} - Stock: ${product.stock}"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showProductDialog(product: product),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteProduct(product.id),
                    ),
                  ],
                ),
              );
            },
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductDialog(), // Llama al diálogo sin producto para crear
        child: Icon(Icons.add),
      ),
    );
  }
}