import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';

/// One suggested payment: [from] pays [to].
final class Debt extends Equatable {
  const Debt({required this.from, required this.to, required this.amountMinor});

  final PersonRef from;
  final PersonRef to;
  final int amountMinor;

  @override
  List<Object?> get props => [from, to, amountMinor];
}

/// Balances of one group, worked out on the phone from its expenses.
/// Positive = the person is owed money; negative = they owe.
final class GroupBalances extends Equatable {
  const GroupBalances({
    required this.balances,
    required this.people,
    required this.owed,
  });

  /// Rules from `04-domain-rules.md` ("Group balances").
  factory GroupBalances.compute({
    required List<PersonRef> members,
    required List<ExpenseEntity> expenses,
  }) {
    final balances = <String, int>{for (final member in members) member.id: 0};
    final people = <String, PersonRef>{
      for (final member in members) member.id: member,
    };
    final owed = <String, Map<String, int>>{};
    for (final expense in expenses) {
      if (expense.type != ExpenseType.split) {
        continue;
      }
      final payer = expense.payer;
      people.putIfAbsent(payer.id, () => payer);
      for (final split in expense.splits) {
        if (split.userId == payer.id) {
          continue;
        }
        if (split.isPaid && !expense.isSettlement) {
          continue;
        }
        people.putIfAbsent(split.userId, () => split.person);
        balances[payer.id] = (balances[payer.id] ?? 0) + split.amountMinor;
        balances[split.userId] =
            (balances[split.userId] ?? 0) - split.amountMinor;
        final row = owed.putIfAbsent(split.userId, () => <String, int>{});
        row[payer.id] = (row[payer.id] ?? 0) + split.amountMinor;
      }
    }
    return GroupBalances(balances: balances, people: people, owed: owed);
  }

  final Map<String, int> balances;
  final Map<String, PersonRef> people;

  /// `owed[a][b]`: how much a owes b before netting.
  final Map<String, Map<String, int>> owed;

  int balanceOf(String userId) => balances[userId] ?? 0;

  /// Suggested payments. Simplify on: fewest payments across the group
  /// (greedy, largest first, ties by user ID). Off: pairwise netting.
  List<Debt> debts({required bool simplify}) =>
      simplify ? _simplified() : _pairwise();

  List<Debt> _simplified() {
    int byAmountThenId(MapEntry<String, int> a, MapEntry<String, int> b) {
      final byAmount = b.value.compareTo(a.value);
      return byAmount != 0 ? byAmount : a.key.compareTo(b.key);
    }

    final debtors = [
      for (final entry in balances.entries)
        if (entry.value < 0) MapEntry(entry.key, -entry.value),
    ]..sort(byAmountThenId);
    final creditors = [
      for (final entry in balances.entries)
        if (entry.value > 0) MapEntry(entry.key, entry.value),
    ]..sort(byAmountThenId);

    final debts = <Debt>[];
    var debtorIndex = 0;
    var creditorIndex = 0;
    var debtorLeft = debtors.isEmpty ? 0 : debtors.first.value;
    var creditorLeft = creditors.isEmpty ? 0 : creditors.first.value;
    while (debtorIndex < debtors.length && creditorIndex < creditors.length) {
      final amount = debtorLeft < creditorLeft ? debtorLeft : creditorLeft;
      if (amount > 0) {
        debts.add(
          Debt(
            from: _person(debtors[debtorIndex].key),
            to: _person(creditors[creditorIndex].key),
            amountMinor: amount,
          ),
        );
      }
      debtorLeft -= amount;
      creditorLeft -= amount;
      if (debtorLeft == 0) {
        debtorIndex++;
        if (debtorIndex < debtors.length) {
          debtorLeft = debtors[debtorIndex].value;
        }
      }
      if (creditorLeft == 0) {
        creditorIndex++;
        if (creditorIndex < creditors.length) {
          creditorLeft = creditors[creditorIndex].value;
        }
      }
    }
    return debts;
  }

  List<Debt> _pairwise() {
    final ids = people.keys.toList()..sort();
    final debts = <Debt>[];
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final a = ids[i];
        final b = ids[j];
        final net = (owed[a]?[b] ?? 0) - (owed[b]?[a] ?? 0);
        if (net > 0) {
          debts.add(Debt(from: _person(a), to: _person(b), amountMinor: net));
        } else if (net < 0) {
          debts.add(Debt(from: _person(b), to: _person(a), amountMinor: -net));
        }
      }
    }
    return debts;
  }

  PersonRef _person(String id) => people[id] ?? PersonRef(id: id, name: '');

  @override
  List<Object?> get props => [balances, people, owed];
}
