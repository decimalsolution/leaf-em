class PricingData {
  final double stateBasePrice;
  final double stateExtraPrice;
  final double checkerBasePrice;
  final double checkerExtraPrice;

  const PricingData({
    required this.stateBasePrice,
    required this.stateExtraPrice,
    required this.checkerBasePrice,
    required this.checkerExtraPrice,
  });

  factory PricingData.fromJson(Map<String, dynamic> json) {
    return PricingData(
      stateBasePrice: (json['state_base_price'] ?? 0).toDouble(),
      stateExtraPrice: (json['state_extra_price'] ?? 0).toDouble(),
      checkerBasePrice: (json['checker_base_price'] ?? 0).toDouble(),
      checkerExtraPrice: (json['checker_extra_price'] ?? 0).toDouble(),
    );
  }

  double calculateTotalPrice() {
    return stateBasePrice +
        stateExtraPrice +
        checkerBasePrice +
        checkerExtraPrice;
  }

  Map<String, dynamic> toJson() {
    return {
      'state_base_price': stateBasePrice,
      'state_extra_price': stateExtraPrice,
      'checker_base_price': checkerBasePrice,
      'checker_extra_price': checkerExtraPrice,
    };
  }
}
