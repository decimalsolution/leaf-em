import 'package:flutter/material.dart';
import 'package:leaf_em/services/card_service.dart';

class PaymentCard {
  final String id;
  String cardHolderName;
  String cardNumber;
  String expiryDate;
  String cvv;
  bool isDefault;

  PaymentCard({
    required this.id,
    required this.cardHolderName,
    required this.cardNumber,
    required this.expiryDate,
    required this.cvv,
    this.isDefault = false,
  });

  String get maskedCardNumber {
    if (cardNumber.length < 4) {
      return cardNumber;
    }
    return '**** **** **** ${cardNumber.substring(cardNumber.length - 4)}';
  }

  PaymentCard copyWith({
    String? cardHolderName,
    String? cardNumber,
    String? expiryDate,
    String? cvv,
    bool? isDefault,
  }) {
    return PaymentCard(
      id: id,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      cardNumber: cardNumber ?? this.cardNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      cvv: cvv ?? this.cvv,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  // Add this factory constructor to map backend card structure
  factory PaymentCard.fromJson(Map<String, dynamic> json) {
    return PaymentCard(
      id: json['_id']?.toString() ?? '',
      cardHolderName: json['name'] ?? '',
      cardNumber:
          json['card_digits'] != null
              ? '**** **** **** ${json['card_digits']}'
              : '',
      expiryDate:
          (json['exp_month'] != null && json['exp_year'] != null)
              ? '${json['exp_month']}/${json['exp_year'].toString().substring(json['exp_year'].toString().length - 2)}'
              : '',
      cvv: json['cvc'] ?? '',
      isDefault: json['is_default'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cardHolderName': cardHolderName,
      'cardNumber': cardNumber,
      'expiryDate': expiryDate,
      'cvv': cvv,
      'isDefault': isDefault,
    };
  }
}

class PaymentCardProvider extends ChangeNotifier {
  final List<PaymentCard> _cards = [];

  List<PaymentCard> get cards => _cards;

  PaymentCard? get defaultCard =>
      _cards.isNotEmpty
          ? _cards.firstWhere(
            (card) => card.isDefault,
            orElse: () => _cards.first,
          )
          : null;

  void addCard(PaymentCard card) {
    // If this is the first card or it's set as default, ensure it's the only default
    if (_cards.isEmpty || card.isDefault) {
      for (var existingCard in _cards) {
        existingCard.isDefault = false;
      }
    }

    _cards.add(card);
    notifyListeners();
  }

  void updateCard(PaymentCard updatedCard) {
    final index = _cards.indexWhere((card) => card.id == updatedCard.id);
    if (index >= 0) {
      // If updated card is set as default, update all other cards
      if (updatedCard.isDefault) {
        for (var card in _cards) {
          card.isDefault = card.id == updatedCard.id;
        }
      }

      _cards[index] = updatedCard;
      notifyListeners();
    }
  }

  void setDefaultCard(String cardId) {
    for (var card in _cards) {
      card.isDefault = card.id == cardId;
    }
    notifyListeners();
  }

  // Add this method to fetch cards from backend
  Future<void> fetchCardsFromBackend() async {
    final cardService = CardService();
    final result = await cardService.fetchCards();

    if (result['success'] == true && result['data'] is List) {
      _cards.clear();
      for (final cardJson in result['data']) {
        _cards.add(PaymentCard.fromJson(cardJson));
      }
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> deleteCard(String cardId) async {
    final cardService = CardService();
    final result = await cardService.deleteCard(cardId);

    if (result['success'] == true) {
      final wasDefault =
          _cards
              .firstWhere(
                (card) => card.id == cardId,
                orElse:
                    () => PaymentCard(
                      id: '',
                      cardHolderName: '',
                      cardNumber: '',
                      expiryDate: '',
                      cvv: '',
                    ),
              )
              .isDefault;

      _cards.removeWhere((card) => card.id == cardId);

      // If we removed the default card and there are other cards, make the first one default
      if (wasDefault && _cards.isNotEmpty) {
        _cards.first.isDefault = true;
      }

      notifyListeners();
    }

    return result;
  }

  Future<Map<String, dynamic>> setCardAsDefault(String cardId) async {
    final cardService = CardService();
    final result = await cardService.setCardAsDefault(cardId);

    if (result['success'] == true) {
      // Update local state to reflect the change
      for (var card in _cards) {
        card.isDefault = card.id == cardId;
      }
      notifyListeners();
    }

    return result;
  }
}
