import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../core/utils/nacar_dates.dart';
import '../../../core/utils/validators.dart';

@immutable
class GuaranteeCard extends Equatable {
  const GuaranteeCard({
    required this.brand,
    required this.last4,
    required this.expiry,
    required this.isDefault,
  });

  final String brand;
  final String last4;
  final String expiry;
  final bool isDefault;

  bool get isVisaStyle => brand == 'Visa';

  GuaranteeCard copyWith({
    String? brand,
    String? last4,
    String? expiry,
    bool? isDefault,
  }) {
    return GuaranteeCard(
      brand: brand ?? this.brand,
      last4: last4 ?? this.last4,
      expiry: expiry ?? this.expiry,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props => [brand, last4, expiry, isDefault];
}

abstract interface class CardRepository {
  List<GuaranteeCard> getAccountCards();
  List<GuaranteeCard> getGuestCards();
  void setAccountCards(List<GuaranteeCard> cards);
  void setGuestCards(List<GuaranteeCard> cards);
}

class InMemoryCardRepository implements CardRepository {
  InMemoryCardRepository() {
    _accountCards = [
      const GuaranteeCard(
        brand: 'Visa',
        last4: '4242',
        expiry: '08/28',
        isDefault: true,
      ),
      const GuaranteeCard(
        brand: 'Mastercard',
        last4: '5100',
        expiry: '03/27',
        isDefault: false,
      ),
    ];
    _guestCards = [];
  }

  late List<GuaranteeCard> _accountCards;
  late List<GuaranteeCard> _guestCards;

  @override
  List<GuaranteeCard> getAccountCards() => List.unmodifiable(_accountCards);

  @override
  List<GuaranteeCard> getGuestCards() => List.unmodifiable(_guestCards);

  @override
  void setAccountCards(List<GuaranteeCard> cards) {
    _accountCards = List.of(cards);
  }

  @override
  void setGuestCards(List<GuaranteeCard> cards) {
    _guestCards = List.of(cards);
  }
}

class GuaranteeCardsState extends Equatable {
  const GuaranteeCardsState({
    required this.accountCards,
    required this.guestCards,
    this.numberError = false,
    this.expiryError = false,
    this.cvvError = false,
  });

  final List<GuaranteeCard> accountCards;
  final List<GuaranteeCard> guestCards;
  final bool numberError;
  final bool expiryError;
  final bool cvvError;

  List<GuaranteeCard> cardsFor({required bool isLoggedIn}) =>
      isLoggedIn ? accountCards : guestCards;

  GuaranteeCard? defaultCardFor({required bool isLoggedIn}) {
    final list = cardsFor(isLoggedIn: isLoggedIn);
    if (list.isEmpty) return null;
    for (final c in list) {
      if (c.isDefault) return c;
    }
    return list.first;
  }

  GuaranteeCardsState copyWith({
    List<GuaranteeCard>? accountCards,
    List<GuaranteeCard>? guestCards,
    bool? numberError,
    bool? expiryError,
    bool? cvvError,
  }) {
    return GuaranteeCardsState(
      accountCards: accountCards ?? this.accountCards,
      guestCards: guestCards ?? this.guestCards,
      numberError: numberError ?? this.numberError,
      expiryError: expiryError ?? this.expiryError,
      cvvError: cvvError ?? this.cvvError,
    );
  }

  @override
  List<Object?> get props => [
        accountCards,
        guestCards,
        numberError,
        expiryError,
        cvvError,
      ];
}

class GuaranteeCardsCubit extends Cubit<GuaranteeCardsState> {
  GuaranteeCardsCubit({
    required CardRepository repository,
    required this._clock,
  })  : _repository = repository,
        super(
          GuaranteeCardsState(
            accountCards: repository.getAccountCards(),
            guestCards: repository.getGuestCards(),
          ),
        );

  final CardRepository _repository;
  final NacarClock _clock;

  void clearFormErrors() {
    emit(
      state.copyWith(
        numberError: false,
        expiryError: false,
        cvvError: false,
      ),
    );
  }

  void selectDefault({required bool isLoggedIn, required int index}) {
    final current = List<GuaranteeCard>.from(
      state.cardsFor(isLoggedIn: isLoggedIn),
    );
    if (index < 0 || index >= current.length) return;
    final updated = [
      for (var i = 0; i < current.length; i++)
        current[i].copyWith(isDefault: i == index),
    ];
    if (isLoggedIn) {
      _repository.setAccountCards(updated);
      emit(state.copyWith(accountCards: updated));
    } else {
      _repository.setGuestCards(updated);
      emit(state.copyWith(guestCards: updated));
    }
  }

  bool validateAndAddCard({
    required bool isLoggedIn,
    required String number,
    required String expiry,
    required String cvv,
  }) {
    final okNumber = Validators.isValidLuhn(number);
    final okExpiry = Validators.isValidExpiry(expiry, now: _clock.now());
    final okCvv = Validators.isValidCvv(cvv);

    if (!okNumber || !okExpiry || !okCvv) {
      emit(
        state.copyWith(
          numberError: !okNumber,
          expiryError: !okExpiry,
          cvvError: !okCvv,
        ),
      );
      return false;
    }

    final cleanDigits = Validators.digitsOnly(number);
    final brand = Validators.detectCardBrand(cleanDigits);
    final last4 = cleanDigits.substring(cleanDigits.length - 4);
    final newCard = GuaranteeCard(
      brand: brand,
      last4: last4,
      expiry: expiry.trim(),
      isDefault: true,
    );

    final current = state
        .cardsFor(isLoggedIn: isLoggedIn)
        .map((c) => c.copyWith(isDefault: false))
        .toList()
      ..add(newCard);

    if (isLoggedIn) {
      _repository.setAccountCards(current);
      emit(
        state.copyWith(
          accountCards: current,
          numberError: false,
          expiryError: false,
          cvvError: false,
        ),
      );
    } else {
      _repository.setGuestCards(current);
      emit(
        state.copyWith(
          guestCards: current,
          numberError: false,
          expiryError: false,
          cvvError: false,
        ),
      );
    }
    return true;
  }
}
