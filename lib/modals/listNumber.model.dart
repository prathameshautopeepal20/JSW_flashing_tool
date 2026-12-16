// // class ListNumber {
// //   int? count;
// //   dynamic next;
// //   dynamic previous;
// //   List<Result>? results;

// //   ListNumber({
// //     this.count,
// //     this.next,
// //     this.previous,
// //     this.results,
// //   });

// //   factory ListNumber.fromJson(Map<String, dynamic> json) => ListNumber(
// //         count: json["count"],
// //         next: json["next"],
// //         previous: json["previous"],
// //         results: json["results"] == null
// //             ? []
// //             : List<Result>.from(
// //                 json["results"]!.map((x) => Result.fromJson(x))),
// //       );

// //   Map<String, dynamic> toJson() => {
// //         "count": count,
// //         "next": next,
// //         "previous": previous,
// //         "results": results == null
// //             ? []
// //             : List<dynamic>.from(results!.map((x) => x.toJson())),
// //       };
// // }

// // class Result {
// //   int? id;
// //   String? variantCode;
// //   String? description;
// //   int? oem;
// //   dynamic vinNo;
// //   String? isActive;
// //   int? vehicleModel;
// //   int? subModel;
// //   int? modelYear;
// //   List<DatasetEcu>? dDatasetEcu;
// //   List<DatasetEcu>? tDatasetEcu;
// //   List<ProdbudVariantHarness>? prodbudVariantHarness;

// //   Result({
// //     this.id,
// //     this.variantCode,
// //     this.description,
// //     this.oem,
// //     this.vinNo,
// //     this.isActive,
// //     this.vehicleModel,
// //     this.subModel,
// //     this.modelYear,
// //     this.dDatasetEcu,
// //     this.tDatasetEcu,
// //     this.prodbudVariantHarness,
// //   });

// //   factory Result.fromJson(Map<String, dynamic> json) => Result(
// //         id: json["id"],
// //         variantCode: json["variant_code"],
// //         description: json["description"],
// //         oem: json["oem"],
// //         vinNo: json["vin_no"],
// //         isActive: json["is_active"],
// //         vehicleModel: json["vehicle_model"],
// //         subModel: json["sub_model"],
// //         modelYear: json["model_year"],
// //         dDatasetEcu: json["d_dataset_ecu"] == null
// //             ? []
// //             : List<DatasetEcu>.from(
// //                 json["d_dataset_ecu"]!.map((x) => DatasetEcu.fromJson(x))),
// //         tDatasetEcu: json["t_dataset_ecu"] == null
// //             ? []
// //             : List<DatasetEcu>.from(
// //                 json["t_dataset_ecu"]!.map((x) => DatasetEcu.fromJson(x))),
// //         prodbudVariantHarness: json["prodbud_variant_harness"] == null
// //             ? []
// //             : List<ProdbudVariantHarness>.from(json["prodbud_variant_harness"]!
// //                 .map((x) => ProdbudVariantHarness.fromJson(x))),
// //       );

// //   Map<String, dynamic> toJson() => {
// //         "id": id,
// //         "variant_code": variantCode,
// //         "description": description,
// //         "oem": oem,
// //         "vin_no": vinNo,
// //         "is_active": isActive,
// //         "vehicle_model": vehicleModel,
// //         "sub_model": subModel,
// //         "model_year": modelYear,
// //         "d_dataset_ecu": dDatasetEcu == null
// //             ? []
// //             : List<dynamic>.from(dDatasetEcu!.map((x) => x.toJson())),
// //         "t_dataset_ecu": tDatasetEcu == null
// //             ? []
// //             : List<dynamic>.from(tDatasetEcu!.map((x) => x.toJson())),
// //         "prodbud_variant_harness": prodbudVariantHarness == null
// //             ? []
// //             : List<dynamic>.from(prodbudVariantHarness!.map((x) => x.toJson())),
// //       };
// // }

// // class DatasetEcu {
// //   int? id;
// //   int? ecu;
// //   String? dataFile;
// //   bool? isLatest;
// //   bool? isActive;

// //   DatasetEcu({
// //     this.id,
// //     this.ecu,
// //     this.dataFile,
// //     this.isLatest,
// //     this.isActive,
// //   });

// //   factory DatasetEcu.fromJson(Map<String, dynamic> json) => DatasetEcu(
// //         id: json["id"],
// //         ecu: json["ecu"],
// //         dataFile: json["data_file"],
// //         isLatest: json["is_latest"],
// //         isActive: json["is_active"],
// //       );

// //   Map<String, dynamic> toJson() => {
// //         "id": id,
// //         "ecu": ecu,
// //         "data_file": dataFile,
// //         "is_latest": isLatest,
// //         "is_active": isActive,
// //       };
// // }

// // class ProdbudVariantHarness {
// //   int? id;
// //   String? name;
// //   String? stationType;
// //   String? harnessType;
// //   bool? isActive;
// //   List<Receipe>? receipes;

// //   ProdbudVariantHarness({
// //     this.id,
// //     this.name,
// //     this.stationType,
// //     this.harnessType,
// //     this.isActive,
// //     this.receipes,
// //   });

// //   factory ProdbudVariantHarness.fromJson(Map<String, dynamic> json) =>
// //       ProdbudVariantHarness(
// //         id: json["id"],
// //         name: json["name"],
// //         stationType: json["station_type"],
// //         harnessType: json["harness_type"],
// //         isActive: json["is_active"],
// //         receipes: json["receipes"] == null
// //             ? []
// //             : List<Receipe>.from(
// //                 json["receipes"]!.map((x) => Receipe.fromJson(x))),
// //       );

// //   Map<String, dynamic> toJson() => {
// //         "id": id,
// //         "name": name,
// //         "station_type": stationType,
// //         "harness_type": harnessType,
// //         "is_active": isActive,
// //         "receipes": receipes == null
// //             ? []
// //             : List<dynamic>.from(receipes!.map((x) => x.toJson())),
// //       };
// // }

// // class Receipe {
// //   int? id;
// //   String? sensorName;
// //   int? regAddress;
// //   String? type;
// //   String? value;
// //   String? unit;
// //   int? pinNo;
// //   bool? isActive;

// //   Receipe({
// //     this.id,
// //     this.sensorName,
// //     this.regAddress,
// //     this.type,
// //     this.value,
// //     this.unit,
// //     this.pinNo,
// //     this.isActive,
// //   });

// //   factory Receipe.fromJson(Map<String, dynamic> json) => Receipe(
// //         id: json["id"],
// //         sensorName: json["sensor_name"],
// //         regAddress: json["reg_address"],
// //         type: json["type"],
// //         value: json["value"],
// //         unit: json["unit"],
// //         pinNo: json["pin_no"],
// //         isActive: json["is_active"],
// //       );

// //   Map<String, dynamic> toJson() => {
// //         "id": id,
// //         "sensor_name": sensorName,
// //         "reg_address": regAddress,
// //         "type": type,
// //         "value": value,
// //         "unit": unit,
// //         "pin_no": pinNo,
// //         "is_active": isActive,
// //       };
// // }
// // // ─────────────────────────────────────────────────────────────────────
// // Safe readers: the server may send 145 or "145", true or "active", 7 or
// // "MD1CS162". Each field is converted to the type the app expects, so a
// // value that arrives in another type can never break the List No scan.
// // ─────────────────────────────────────────────────────────────────────

// /// 145 or "145" → 145;  anything that is not a whole number → null.
// int? _asInt(dynamic v) {
//   if (v == null) return null;
//   if (v is int) return v;
//   if (v is num) return v.toInt();
//   return int.tryParse(v.toString().trim());
// }

// /// true / "true" / "active" / 1 → true;  false / "false" / "inactive" / 0 → false.
// bool? _asBool(dynamic v) {
//   if (v == null) return null;
//   if (v is bool) return v;
//   if (v is num) return v != 0;
//   final t = v.toString().trim().toLowerCase();
//   if (t == 'true' || t == 'active' || t == '1' || t == 'yes') return true;
//   if (t == 'false' || t == 'inactive' || t == '0' || t == 'no') return false;
//   return null;
// }

// /// 7 or "MD1CS162" → text.
// String? _asStr(dynamic v) => v?.toString();

// /// Text, but an empty text ("") counts as "no value" → null.
// String? _asText(dynamic v) {
//   final t = v?.toString().trim();
//   return (t == null || t.isEmpty) ? null : t;
// }

// class ListNumber {
//   int? count;
//   dynamic next;
//   dynamic previous;
//   List<Result>? results;

//   ListNumber({
//     this.count,
//     this.next,
//     this.previous,
//     this.results,
//   });

//   factory ListNumber.fromJson(Map<String, dynamic> json) => ListNumber(
//         count: _asInt(json["count"]),
//         next: json["next"],
//         previous: json["previous"],
//         results: json["results"] == null
//             ? []
//             : List<Result>.from(
//                 json["results"]!.map((x) => Result.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "count": count,
//         "next": next,
//         "previous": previous,
//         "results": results == null
//             ? []
//             : List<dynamic>.from(results!.map((x) => x.toJson())),
//       };
// }

// /// NOTE: this Result merges TWO real, confirmed API shapes seen from
// /// this endpoint:
// ///  - variant_ecu (nested DataFile object, .dataFile.dataFile) — used
// ///    by the Test Station's home_page_controller.dart.
// ///  - d_dataset_ecu / t_dataset_ecu (plain string data_file) — used by
// ///    PFS's List Number resolution.
// /// Both are parsed here so neither station's code breaks; a given API
// /// response may populate one, the other, or both.
// class Result {
//   int? id;
//   String? variantCode;
//   String? description;
//   int? oem;
//   dynamic vinNo;
//   String? isActive;
//   int? vehicleModel;
//   int? subModel;
//   int? modelYear;
//   bool? isContinuityTest;
//   List<VariantEcu>? variantEcu;
//   List<DatasetEcu>? dDatasetEcu;
//   List<DatasetEcu>? tDatasetEcu;
//   List<ProdbudVariantHarness>? prodbudVariantHarness;

//   Result({
//     this.id,
//     this.variantCode,
//     this.description,
//     this.oem,
//     this.vinNo,
//     this.isActive,
//     this.vehicleModel,
//     this.subModel,
//     this.modelYear,
//     this.isContinuityTest,
//     this.variantEcu,
//     this.dDatasetEcu,
//     this.tDatasetEcu,
//     this.prodbudVariantHarness,
//   });

//   factory Result.fromJson(Map<String, dynamic> json) => Result(
//         id: _asInt(json["id"]),
//         variantCode: _asStr(json["variant_code"]),
//         description: _asStr(json["description"]),
//         oem: _asInt(json["oem"]),
//         vinNo: json["vin_no"],
//         isActive: _asStr(json["is_active"]),
//         vehicleModel: _asInt(json["vehicle_model"]),
//         subModel: _asInt(json["sub_model"]),
//         modelYear: _asInt(json["model_year"]),
//         isContinuityTest: _asBool(json["is_continuity_test"]),
//         variantEcu: json["variant_ecu"] == null
//             ? []
//             : List<VariantEcu>.from(
//                 json["variant_ecu"]!.map((x) => VariantEcu.fromJson(x))),
//         dDatasetEcu: json["d_dataset_ecu"] == null
//             ? []
//             : List<DatasetEcu>.from(
//                 json["d_dataset_ecu"]!.map((x) => DatasetEcu.fromJson(x))),
//         tDatasetEcu: json["t_dataset_ecu"] == null
//             ? []
//             : List<DatasetEcu>.from(
//                 json["t_dataset_ecu"]!.map((x) => DatasetEcu.fromJson(x))),
//         prodbudVariantHarness: json["prodbud_variant_harness"] == null
//             ? []
//             : List<ProdbudVariantHarness>.from(json["prodbud_variant_harness"]!
//                 .map((x) => ProdbudVariantHarness.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "variant_code": variantCode,
//         "description": description,
//         "oem": oem,
//         "vin_no": vinNo,
//         "is_active": isActive,
//         "vehicle_model": vehicleModel,
//         "sub_model": subModel,
//         "model_year": modelYear,
//         "is_continuity_test": isContinuityTest,
//         "variant_ecu": variantEcu == null
//             ? []
//             : List<dynamic>.from(variantEcu!.map((x) => x.toJson())),
//         "d_dataset_ecu": dDatasetEcu == null
//             ? []
//             : List<dynamic>.from(dDatasetEcu!.map((x) => x.toJson())),
//         "t_dataset_ecu": tDatasetEcu == null
//             ? []
//             : List<dynamic>.from(tDatasetEcu!.map((x) => x.toJson())),
//         "prodbud_variant_harness": prodbudVariantHarness == null
//             ? []
//             : List<dynamic>.from(prodbudVariantHarness!.map((x) => x.toJson())),
//       };
// }

// /// The Test Station's original shape — data_file is a nested object.
// class VariantEcu {
//   int? id;
//   int? ecu;
//   DataFile? dataFile;
//   bool? isLatest;
//   bool? isActive;

//   VariantEcu({
//     this.id,
//     this.ecu,
//     this.dataFile,
//     this.isLatest,
//     this.isActive,
//   });

//   factory VariantEcu.fromJson(Map<String, dynamic> json) => VariantEcu(
//         id: _asInt(json["id"]),
//         ecu: _asInt(json["ecu"]),
//         dataFile: json["data_file"] == null
//             ? null
//             : DataFile.fromJson(json["data_file"]),
//         isLatest: _asBool(json["is_latest"]),
//         isActive: _asBool(json["is_active"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "ecu": ecu,
//         "data_file": dataFile?.toJson(),
//         "is_latest": isLatest,
//         "is_active": isActive,
//       };
// }

// class DataFile {
//   int? id;
//   String? sequenceFileName;
//   String? dataFile;
//   String? hexSrecFile;

//   DataFile({
//     this.id,
//     this.sequenceFileName,
//     this.dataFile,
//     this.hexSrecFile,
//   });

//   factory DataFile.fromJson(Map<String, dynamic> json) => DataFile(
//         id: _asInt(json["id"]),
//         sequenceFileName: _asStr(json["sequence_file_name"]),
//         dataFile: _asStr(json["data_file"]),
//         hexSrecFile: _asStr(json["hex_srec_file"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "sequence_file_name": sequenceFileName,
//         "data_file": dataFile,
//         "hex_srec_file": hexSrecFile,
//       };
// }

// /// PFS's confirmed shape — data_file is a plain URL string, and
// /// there are two separate arrays (d/t dataset) instead of one.
// class DatasetEcu {
//   int? id;
//   int? ecu;
//   String? dataFile;
//   bool? isLatest;
//   bool? isActive;

//   DatasetEcu({
//     this.id,
//     this.ecu,
//     this.dataFile,
//     this.isLatest,
//     this.isActive,
//   });

//   factory DatasetEcu.fromJson(Map<String, dynamic> json) => DatasetEcu(
//         id: _asInt(json["id"]),
//         ecu: _asInt(json["ecu"]),
//         dataFile: _asStr(json["data_file"]),
//         isLatest: _asBool(json["is_latest"]),
//         isActive: _asBool(json["is_active"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "ecu": ecu,
//         "data_file": dataFile,
//         "is_latest": isLatest,
//         "is_active": isActive,
//       };
// }

// class ProdbudVariantHarness {
//   int? id;
//   String? name;
//   String? stationType;
//   String? harnessType;
//   bool? isActive;
//   List<Receipe>? receipes;

//   ProdbudVariantHarness({
//     this.id,
//     this.name,
//     this.stationType,
//     this.harnessType,
//     this.isActive,
//     this.receipes,
//   });

//   factory ProdbudVariantHarness.fromJson(Map<String, dynamic> json) =>
//       ProdbudVariantHarness(
//         id: _asInt(json["id"]),
//         name: _asStr(json["name"]),
//         stationType: _asStr(json["station_type"]),
//         harnessType: _asStr(json["harness_type"]),
//         isActive: _asBool(json["is_active"]),
//         receipes: json["receipes"] == null
//             ? []
//             : List<Receipe>.from(
//                 json["receipes"]!.map((x) => Receipe.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "name": name,
//         "station_type": stationType,
//         "harness_type": harnessType,
//         "is_active": isActive,
//         "receipes": receipes == null
//             ? []
//             : List<dynamic>.from(receipes!.map((x) => x.toJson())),
//       };
// }

// class Receipe {
//   int? id;
//   String? sensorName;
//   int? regAddress;
//   String? type;
//   String? value;
//   String? unit;
//     int? pinNo;
//   String? frame; // CAN recipes: the 8 data bytes, e.g. "00 34 45 56 23 23 34 ff"
//   int? freq; // CAN recipes: frequency, e.g. 10000
//   String? frameId; // CAN recipes: the CAN id, e.g. "20 10"

//   /// type == "CAN": this recipe is a CAN frame, not a PLC register.
//   bool get isCan => (type ?? '').trim().toUpperCase() == 'CAN';

//   /// 10000 -> "27 10" (at least 2 bytes); null when there is no freq.
//   String? get freqHex {
//     final f = freq;
//     if (f == null || f < 0) return null;
//     var h = f.toRadixString(16).toUpperCase();
//     if (h.length % 2 == 1) h = '0$h';
//     // 1 byte when it fits (the dongle's cycle time is one byte), else 2 or more
  //     if (h.length < 4) h = h.padLeft(4, '0'); // 2 bytes: 1000 -> 03 E8, 20 -> 00 14
//     return [for (var i = 0; i < h.length; i += 2) h.substring(i, i + 2)]
//         .join(' ');
//   }

//   /// "10000 → 27 10" for the screen.
//   String get freqText => freq == null ? '-' : '$freq → ${freqHex ?? '-'}';
//   bool? isActive;

//   Receipe({
//     this.id,
//     this.sensorName,
//     this.regAddress,
//     this.type,
//     this.value,
//     this.unit,
//     this.pinNo,
//     this.frame,
//     this.freq,
//     this.frameId,
//     this.isActive,
//   });

//   factory Receipe.fromJson(Map<String, dynamic> json) => Receipe(
//         id: _asInt(json["id"]),
//         sensorName: _asStr(json["sensor_name"]),
//         regAddress: _asInt(json["reg_address"]),
//         type: _asStr(json["type"]),
//         value: _asStr(json["value"]),
//         unit: _asStr(json["unit"]),
//                pinNo: _asInt(json["pin_no"]),
//         frame: _asText(json["frame"]),
//         freq: _asInt(json["freq"]),
//         frameId: _asText(json["frame_id"]),
//         isActive: _asBool(json["is_active"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "sensor_name": sensorName,
//         "reg_address": regAddress,
//         "type": type,
//         "value": value,
//         "unit": unit,
//         "pin_no": pinNo,
//         "frame": frame,
//         "freq": freq,
//         "frame_id": frameId,
//         "is_active": isActive,
//       };
// }
// ─────────────────────────────────────────────────────────────────────
// Safe readers: the server may send 145 or "145", true or "active", 7 or
// "MD1CS162". Each field is converted to the type the app expects, so a
// value that arrives in another type can never break the List No scan.
// ─────────────────────────────────────────────────────────────────────

/// 145 or "145" → 145;  anything that is not a whole number → null.
int? _asInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim());
}

/// true / "true" / "active" / 1 → true;  false / "false" / "inactive" / 0 → false.
bool? _asBool(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final t = v.toString().trim().toLowerCase();
  if (t == 'true' || t == 'active' || t == '1' || t == 'yes') return true;
  if (t == 'false' || t == 'inactive' || t == '0' || t == 'no') return false;
  return null;
}

/// 7 or "MD1CS162" → text.
String? _asStr(dynamic v) => v?.toString();

/// Text, but an empty text ("") counts as "no value" → null.
String? _asText(dynamic v) {
  final t = v?.toString().trim();
  return (t == null || t.isEmpty) ? null : t;
}

class ListNumber {
  int? count;
  dynamic next;
  dynamic previous;
  List<Result>? results;

  ListNumber({
    this.count,
    this.next,
    this.previous,
    this.results,
  });

  factory ListNumber.fromJson(Map<String, dynamic> json) => ListNumber(
        count: _asInt(json["count"]),
        next: json["next"],
        previous: json["previous"],
        results: json["results"] == null
            ? []
            : List<Result>.from(
                json["results"]!.map((x) => Result.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "count": count,
        "next": next,
        "previous": previous,
        "results": results == null
            ? []
            : List<dynamic>.from(results!.map((x) => x.toJson())),
      };
}

/// NOTE: this Result merges TWO real, confirmed API shapes seen from
/// this endpoint:
///  - variant_ecu (nested DataFile object, .dataFile.dataFile) — used
///    by the Test Station's home_page_controller.dart.
///  - d_dataset_ecu / t_dataset_ecu (plain string data_file) — used by
///    PFS's List Number resolution.
/// Both are parsed here so neither station's code breaks; a given API
/// response may populate one, the other, or both.
class Result {
  int? id;
  String? variantCode;
  String? description;
  int? oem;
  dynamic vinNo;
  String? isActive;
  int? vehicleModel;
  int? subModel;
  int? modelYear;
  bool? isContinuityTest;
  List<VariantEcu>? variantEcu;
  List<DatasetEcu>? dDatasetEcu;
  List<DatasetEcu>? tDatasetEcu;
  List<ProdbudVariantHarness>? prodbudVariantHarness;

  Result({
    this.id,
    this.variantCode,
    this.description,
    this.oem,
    this.vinNo,
    this.isActive,
    this.vehicleModel,
    this.subModel,
    this.modelYear,
    this.isContinuityTest,
    this.variantEcu,
    this.dDatasetEcu,
    this.tDatasetEcu,
    this.prodbudVariantHarness,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        id: _asInt(json["id"]),
        variantCode: _asStr(json["variant_code"]),
        description: _asStr(json["description"]),
        oem: _asInt(json["oem"]),
        vinNo: json["vin_no"],
        isActive: _asStr(json["is_active"]),
        vehicleModel: _asInt(json["vehicle_model"]),
        subModel: _asInt(json["sub_model"]),
        modelYear: _asInt(json["model_year"]),
        isContinuityTest: _asBool(json["is_continuity_test"]),
        variantEcu: json["variant_ecu"] == null
            ? []
            : List<VariantEcu>.from(
                json["variant_ecu"]!.map((x) => VariantEcu.fromJson(x))),
        dDatasetEcu: json["d_dataset_ecu"] == null
            ? []
            : List<DatasetEcu>.from(
                json["d_dataset_ecu"]!.map((x) => DatasetEcu.fromJson(x))),
        tDatasetEcu: json["t_dataset_ecu"] == null
            ? []
            : List<DatasetEcu>.from(
                json["t_dataset_ecu"]!.map((x) => DatasetEcu.fromJson(x))),
        prodbudVariantHarness: json["prodbud_variant_harness"] == null
            ? []
            : List<ProdbudVariantHarness>.from(json["prodbud_variant_harness"]!
                .map((x) => ProdbudVariantHarness.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "variant_code": variantCode,
        "description": description,
        "oem": oem,
        "vin_no": vinNo,
        "is_active": isActive,
        "vehicle_model": vehicleModel,
        "sub_model": subModel,
        "model_year": modelYear,
        "is_continuity_test": isContinuityTest,
        "variant_ecu": variantEcu == null
            ? []
            : List<dynamic>.from(variantEcu!.map((x) => x.toJson())),
        "d_dataset_ecu": dDatasetEcu == null
            ? []
            : List<dynamic>.from(dDatasetEcu!.map((x) => x.toJson())),
        "t_dataset_ecu": tDatasetEcu == null
            ? []
            : List<dynamic>.from(tDatasetEcu!.map((x) => x.toJson())),
        "prodbud_variant_harness": prodbudVariantHarness == null
            ? []
            : List<dynamic>.from(prodbudVariantHarness!.map((x) => x.toJson())),
      };
}

/// The Test Station's original shape — data_file is a nested object.
class VariantEcu {
  int? id;
  int? ecu;
  DataFile? dataFile;
  bool? isLatest;
  bool? isActive;

  VariantEcu({
    this.id,
    this.ecu,
    this.dataFile,
    this.isLatest,
    this.isActive,
  });

  factory VariantEcu.fromJson(Map<String, dynamic> json) => VariantEcu(
        id: _asInt(json["id"]),
        ecu: _asInt(json["ecu"]),
        dataFile: json["data_file"] == null
            ? null
            : DataFile.fromJson(json["data_file"]),
        isLatest: _asBool(json["is_latest"]),
        isActive: _asBool(json["is_active"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "ecu": ecu,
        "data_file": dataFile?.toJson(),
        "is_latest": isLatest,
        "is_active": isActive,
      };
}

class DataFile {
  int? id;
  String? sequenceFileName;
  String? dataFile;
  String? hexSrecFile;

  DataFile({
    this.id,
    this.sequenceFileName,
    this.dataFile,
    this.hexSrecFile,
  });

  factory DataFile.fromJson(Map<String, dynamic> json) => DataFile(
        id: _asInt(json["id"]),
        sequenceFileName: _asStr(json["sequence_file_name"]),
        dataFile: _asStr(json["data_file"]),
        hexSrecFile: _asStr(json["hex_srec_file"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "sequence_file_name": sequenceFileName,
        "data_file": dataFile,
        "hex_srec_file": hexSrecFile,
      };
}

/// PFS's confirmed shape — data_file is a plain URL string, and
/// there are two separate arrays (d/t dataset) instead of one.
class DatasetEcu {
  int? id;
  int? ecu;
  String? dataFile;
  bool? isLatest;
  bool? isActive;

  DatasetEcu({
    this.id,
    this.ecu,
    this.dataFile,
    this.isLatest,
    this.isActive,
  });

  factory DatasetEcu.fromJson(Map<String, dynamic> json) => DatasetEcu(
        id: _asInt(json["id"]),
        ecu: _asInt(json["ecu"]),
        dataFile: _asStr(json["data_file"]),
        isLatest: _asBool(json["is_latest"]),
        isActive: _asBool(json["is_active"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "ecu": ecu,
        "data_file": dataFile,
        "is_latest": isLatest,
        "is_active": isActive,
      };
}

class ProdbudVariantHarness {
  int? id;
  String? name;
  String? stationType;
  String? harnessType;
  bool? isActive;
  List<Receipe>? receipes;

  ProdbudVariantHarness({
    this.id,
    this.name,
    this.stationType,
    this.harnessType,
    this.isActive,
    this.receipes,
  });

  factory ProdbudVariantHarness.fromJson(Map<String, dynamic> json) =>
      ProdbudVariantHarness(
        id: _asInt(json["id"]),
        name: _asStr(json["name"]),
        stationType: _asStr(json["station_type"]),
        harnessType: _asStr(json["harness_type"]),
        isActive: _asBool(json["is_active"]),
        receipes: json["receipes"] == null
            ? []
            : List<Receipe>.from(
                json["receipes"]!.map((x) => Receipe.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "station_type": stationType,
        "harness_type": harnessType,
        "is_active": isActive,
        "receipes": receipes == null
            ? []
            : List<dynamic>.from(receipes!.map((x) => x.toJson())),
      };
}

class Receipe {
  int? id;
  String? sensorName;
  int? regAddress;
  String? type;
  String? value;
  String? unit;
  int? pinNo;
  String? frame; // CAN recipes: the 8 data bytes, e.g. "00 34 45 56 23 23 34 ff"
  int? freq; // CAN recipes: frequency, e.g. 10000
  String? frameId; // CAN recipes: the CAN id, e.g. "20 10"

  /// type == "CAN": this recipe is a CAN frame, not a PLC register.
  bool get isCan => (type ?? '').trim().toUpperCase() == 'CAN';

  /// 10000 -> "27 10" (at least 2 bytes); null when there is no freq.
  String? get freqHex {
    final f = freq;
    if (f == null || f < 0) return null;
    var h = f.toRadixString(16).toUpperCase();
    if (h.length % 2 == 1) h = '0$h';
    return [for (var i = 0; i < h.length; i += 2) h.substring(i, i + 2)]
        .join(' ');
  }

  /// "10000 → 27 10" for the screen.
  String get freqText => freq == null ? '-' : '$freq → ${freqHex ?? '-'}';
  bool? isActive;

  Receipe({
    this.id,
    this.sensorName,
    this.regAddress,
    this.type,
    this.value,
    this.unit,
    this.pinNo,
    this.frame,
    this.freq,
    this.frameId,
    this.isActive,
  });

  factory Receipe.fromJson(Map<String, dynamic> json) => Receipe(
        id: _asInt(json["id"]),
        sensorName: _asStr(json["sensor_name"]),
        regAddress: _asInt(json["reg_address"]),
        type: _asStr(json["type"]),
        value: _asStr(json["value"]),
        unit: _asStr(json["unit"]),
        pinNo: _asInt(json["pin_no"]),
        frame: _asText(json["frame"]),
        freq: _asInt(json["freq"]),
        frameId: _asText(json["frame_id"]),
        isActive: _asBool(json["is_active"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "sensor_name": sensorName,
        "reg_address": regAddress,
        "type": type,
        "value": value,
        "unit": unit,
        "pin_no": pinNo,
        "frame": frame,
        "freq": freq,
        "frame_id": frameId,
        "is_active": isActive,
      };
}