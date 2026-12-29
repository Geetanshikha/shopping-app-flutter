class Order {
  const Order({
    required this.id,
    required this.status,
    required this.total,
    this.createdAt,
    this.shippingAddress,
    this.itemCount = 0,
  });

  final String id;
  final String status;
  final double total;
  final DateTime? createdAt;
  final String? shippingAddress;
  final int itemCount;

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['order_items'];
    final itemCount = rawItems is List
        ? rawItems.length
        : (json['item_count'] as num?)?.toInt() ?? 0;

    return Order(
      id: '${json['id'] ?? json['order_id'] ?? ''}',
      status: '${json['status'] ?? 'pending'}',
      total: double.tryParse(
            '${json['total'] ?? json['total_amount'] ?? json['amount'] ?? 0}',
          ) ??
          0,
      createdAt: DateTime.tryParse(
        '${json['created_at'] ?? json['createdAt'] ?? ''}',
      ),
      shippingAddress: json['shipping_address'] as String? ??
          json['shippingAddress'] as String?,
      itemCount: itemCount,
    );
  }
}
