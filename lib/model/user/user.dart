class User {
  final String id;
  final bool subscriptionActive;
 
  const User({
    required this.id,
    required this.subscriptionActive,
  });

  @override
  String toString() {
    return 'User(id: $id, subscriptionActive: $subscriptionActive)';
  }  
}