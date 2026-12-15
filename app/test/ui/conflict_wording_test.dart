import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/ui/conflict_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, Object?> unit({bool deleted = false}) => {
        'id': 'u1', 'kind': 'individual', 'code': 'UE-104', 'created_at': '2026-12-12T10:00:00Z',
        'modified_at': '2026-12-12T10:00:00Z', 'version': 2, 'deleted': deleted,
      };

  test('an edit clash says both changed', () {
    expect(conflictHeadline(SyncConflict('unit', 'u1', 'edited', unit()), name: 'UE-104'),
        'UE-104 was changed here and on another device.');
  });

  test('an edit clash with a deletion says it was deleted, and what Delete it removes', () {
    expect(conflictHeadline(SyncConflict('unit', 'u1', 'edited', unit(deleted: true)), name: 'UE-104', newTeeth: 2),
        'UE-104 was deleted on another device. You changed it here. Delete it also removes the 2 teeth recorded '
        'here and not yet uploaded.');
  });

  test('a deleted tooth says so', () {
    final tooth = {
      'id': 't1', 'unit_id': 'u1', 'dentition': 'permanent', 'jaw': 'upper', 'side': 'right', 'type': 'm1',
      'created_at': '2026-12-12T10:00:00Z', 'modified_at': '2026-12-12T10:00:00Z', 'version': 2, 'deleted': true,
    };
    expect(conflictHeadline(SyncConflict('tooth', 't1', 'edited', tooth), name: 'UE-104 UM1 right'),
        'UE-104 UM1 right was deleted on another device. You changed it here.');
  });

  test('teeth added after a deletion here', () {
    expect(conflictHeadline(SyncConflict('unit', 'u1', 'has_teeth', unit()), name: 'UE-104'),
        'You deleted UE-104 here, but teeth were added to it on another device.');
  });
}
