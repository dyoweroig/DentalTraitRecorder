import 'dart:io';

import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/data/model.dart';

final catalog = Catalog.fromJson(File('assets/traits/traits.json').readAsStringSync());

var _n = 0;

Tooth tooth(String unitId, Jaw jaw, Side side, ToothType type, Map<String, Object> scores,
        {Dentition dentition = Dentition.permanent}) =>
    Tooth(
        id: 't${_n++}', unitId: unitId, dentition: dentition, jaw: jaw, side: side, type: type, scores: scores);

Unit individual(String id, {Map<String, Object> scores = const {}, Map<String, String> labels = const {}}) =>
    Unit(id: id, kind: UnitKind.individual, code: id, scores: scores, labels: labels);

Unit isolated(String id) => Unit(id: id, kind: UnitKind.isolated, code: id);
