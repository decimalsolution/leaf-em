import 'package:flutter/material.dart';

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

  // Method to get masked card number for display
  String get maskedCardNumber {
    if (cardNumber.length < 4) {
      return cardNumber;
    }
    return '**** **** **** ${cardNumber.substring(cardNumber.length - 4)}';
  }

  // Create a copy of the card with updated values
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

  void deleteCard(String cardId) {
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

  void setDefaultCard(String cardId) {
    for (var card in _cards) {
      card.isDefault = card.id == cardId;
    }
    notifyListeners();
  }
}
