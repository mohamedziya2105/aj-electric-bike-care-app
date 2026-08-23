import 'package:flutter/material.dart';

void main() => runApp(const AjApp());

class Product {
  final String name;
  final String category;
  final double price;
  Product(this.name, this.category, this.price);
}

class CartItem {
  final Product product;
  int qty;
  CartItem(this.product, this.qty);
}

class AjApp extends StatefulWidget {
  const AjApp({super.key});
  @override State<AjApp> createState() => _AjAppState();
}

class _AjAppState extends State<AjApp> {
  final List<Product> products = [
    Product('48V 30Ah LFP Battery', 'Batteries', 25000),
    Product('48V 40A LFP BMS', 'BMS', 1800),
    Product('48V EV Charger', 'Chargers', 2500),
    Product('LFP 3.2V 15Ah Cell', 'Cells', 650),
    Product('EV DC-DC Converter', 'Spare Parts', 1200),
    Product('EV Throttle', 'Spare Parts', 450),
  ];
  final List<CartItem> cart = [];
  String orderStatus = 'Quotation pending';
  String quotationNo = 'AJ-QTN-1001';

  void add(Product p) {
    setState(() {
      final i = cart.indexWhere((x) => x.product.name == p.name);
      if (i >= 0) cart[i].qty++;
      else cart.add(CartItem(p, 1));
    });
  }

  double get total => cart.fold(0, (s, x) => s + x.product.price * x.qty);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: HomePage(
        products: products,
        cart: cart,
        add: add,
        onCartChanged: () => setState(() {}),
        total: total,
        orderStatus: orderStatus,
        quotationNo: quotationNo,
        onStatus: (s) => setState(() => orderStatus = s),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final List<Product> products;
  final List<CartItem> cart;
  final void Function(Product) add;
  final VoidCallback onCartChanged;
  final double total;
  final String orderStatus, quotationNo;
  final void Function(String) onStatus;
  const HomePage({super.key, required this.products, required this.cart, required this.add,
    required this.onCartChanged, required this.total, required this.orderStatus,
    required this.quotationNo, required this.onStatus});

  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(context),
      CartPage(items: widget.cart, onChanged: widget.onCartChanged,
        total: widget.total, onCheckout: () => _quotation(context)),
      OrdersPage(status: widget.orderStatus, quotationNo: widget.quotationNo,
        onPay: () => _payment(context)),
      const AdminPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('AJ Electric Bike Care', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () => setState(() => tab = 1)),
        ],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.local_shipping_outlined), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined), label: 'Admin'),
        ],
      ),
    );
  }

  Widget _home(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(18),
          child: Image.asset('assets/aj_logo.jpg', height: 190, fit: BoxFit.cover)),
        const SizedBox(height: 14),
        Text('EV Battery • Spare Parts • Service', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        const Text('Categories', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: ['Batteries','BMS','Chargers','Cells','Spare Parts','Accessories']
          .map((x) => Chip(label: Text(x))).toList()),
        const SizedBox(height: 20),
        const Text('Popular Products', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...widget.products.map((p) => Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.battery_charging_full)),
            title: Text(p.name),
            subtitle: Text('${p.category}\n₹${p.price.toStringAsFixed(0)}'),
            isThreeLine: true,
            trailing: FilledButton(onPressed: () { widget.add(p); setState(() {}); }, child: const Text('Add')),
          ),
        )),
        const SizedBox(height: 18),
        const Text('Kovilambakkam • Madambakkam', textAlign: TextAlign.center),
        const Text('9884135393  |  9385934632', textAlign: TextAlign.center),
      ],
    );
  }

  void _quotation(BuildContext context) {
    if (widget.cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cart is empty')));
      return;
    }
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Request Quotation'),
      content: const Text('Your cart will be sent as a quotation request. No payment is collected at this stage.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          widget.onStatus('Quotation sent - caller confirmation pending');
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quotation request submitted')));
        }, child: const Text('Request Quotation')),
      ],
    ));
  }

  void _payment(BuildContext context) {
    if (!widget.orderStatus.contains('Confirmed')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order must be confirmed by caller before payment')));
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentPage(onPaid: () {
      widget.onStatus('Payment proof submitted - verification pending');
      Navigator.pop(context);
    })));
  }
}

class CartPage extends StatelessWidget {
  final List<CartItem> items;
  final VoidCallback onChanged;
  final double total;
  final VoidCallback onCheckout;
  const CartPage({super.key, required this.items, required this.onChanged, required this.total, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('My Cart', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        if (items.isEmpty) const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Cart is empty'))),
        ...items.map((x) => Card(child: ListTile(
          title: Text(x.product.name),
          subtitle: Text('₹${x.product.price.toStringAsFixed(0)} × ${x.qty}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () {
              if (x.qty > 1) x.qty--; else items.remove(x);
              onChanged();
            }),
            Text('${x.qty}', style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () { x.qty++; onChanged(); }),
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: () { items.remove(x); onChanged(); }),
          ]),
        ))),
        const SizedBox(height: 12),
        Text('Total: ₹${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: items.isEmpty ? null : onCheckout,
          icon: const Icon(Icons.request_quote), label: const Text('Request Quotation')),
      ],
    );
  }
}

class OrdersPage extends StatelessWidget {
  final String status, quotationNo;
  final VoidCallback onPay;
  const OrdersPage({super.key, required this.status, required this.quotationNo, required this.onPay});

  @override
  Widget build(BuildContext context) {
    final confirmed = status.contains('Confirmed');
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('My Order', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      Card(child: ListTile(title: Text(quotationNo), subtitle: Text(status))),
      const SizedBox(height: 16),
      ...['Quotation requested','Caller confirmation','Order confirmed','Payment verified','Processing','Packed','Shipped','Delivered']
        .map((s) => ListTile(leading: Icon(Icons.check_circle,
          color: s == 'Order confirmed' && !confirmed ? Colors.grey : Colors.green),
          title: Text(s))),
      if (confirmed) FilledButton.icon(onPressed: onPay, icon: const Icon(Icons.qr_code_2), label: const Text('Pay Shop QR')),
    ]);
  }
}

class PaymentPage extends StatelessWidget {
  final VoidCallback onPaid;
  const PaymentPage({super.key, required this.onPaid});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Shop QR Payment')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('AJ ELECTRIC BIKE CARE', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Indian Overseas Bank', textAlign: TextAlign.center),
      const SizedBox(height: 4),
      const Text('UPI: 9884135393@iob', textAlign: TextAlign.center),
      const SizedBox(height: 18),
      Image.asset('assets/payment_qr.jpg', height: 360),
      const SizedBox(height: 12),
      const Text('Pay the confirmed quotation amount using the QR above. Then upload/submit your payment proof to the shop.'),
      const SizedBox(height: 14),
      OutlinedButton.icon(onPressed: onPaid, icon: const Icon(Icons.upload_file), label: const Text('Submit Payment Proof')),
    ]),
  );
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override State<AdminPage> createState() => _AdminPageState();
}
class _AdminPageState extends State<AdminPage> {
  bool confirmed = false;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Admin Panel', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    Card(child: ListTile(leading: const Icon(Icons.request_quote), title: const Text('Quotation AJ-QTN-1001'),
      subtitle: Text(confirmed ? 'Customer confirmed' : 'Caller confirmation pending'),
      trailing: FilledButton(onPressed: () => setState(() => confirmed = true),
        child: Text(confirmed ? 'Confirmed' : 'Confirm')))),
    Card(child: ListTile(leading: const Icon(Icons.inventory_2), title: const Text('Products & Stock'),
      trailing: const Icon(Icons.chevron_right))),
    Card(child: ListTile(leading: const Icon(Icons.payments), title: const Text('Payment Verification'),
      subtitle: const Text('Check payment screenshot before processing'))),
    Card(child: ListTile(leading: const Icon(Icons.local_shipping), title: const Text('Order Status'),
      subtitle: const Text('Processing → Packed → Shipped → Delivered'))),
  ]);
}
