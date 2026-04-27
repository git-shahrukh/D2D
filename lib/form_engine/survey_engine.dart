import 'dart:developer';

class SurveyEngine {
  final Map<String, dynamic> raw;

  /// Flat field metadata (id → field info)
  final Map<String, Map<String, dynamic>> fieldMap = {};

  /// Options for select/chain fields
  final Map<String, List<String>> optionMap = {};

  /// Chain dependency map:
  /// fieldId → { selectedValue → [nextFieldIds] }
  final Map<String, Map<String, List<String>>> chainMap = {};

final Map<String, Set<String>> dependencyMap = {};
  SurveyEngine(this.raw);


  /// ================================
  /// INIT PROCESSOR
  /// ================================
  void process() {
    log("🚀 SurveyEngine: Starting processing...");

    List fields = raw['fields'] ?? [];

    log("📦 Total fields received: ${fields.length}");

    for (var field in fields) {
      String id = field['id'];

      /// -----------------------------
      /// 1. STORE BASIC FIELD INFO
      /// -----------------------------
      fieldMap[id] = {
        "id": id,
        "label": field['label'],
        "type": field['type'],
        "isRequired": field['isRequired'] ?? false,
        "status": field['status'],
      };

      log("✔ Field registered: ${field['label']} ($id)");

      /// -----------------------------
      /// 2. STORE OPTIONS
      /// -----------------------------
      if (field['options'] != null && field['options'] is List) {
        optionMap[id] = List<String>.from(field['options']);

        log("   └─ Options: ${optionMap[id]}");
      }


      /// -----------------------------
      /// 3. HANDLE CHAIN LOGIC
      /// -----------------------------
      if (field['type'] == 'chain') {
        Map<String, List<String>> localMap = {};

        var configs = field['configs']?['chainConfigs'];

        if (configs != null) {
          for (var config in configs) {
            List values = config['config'] ?? [];
            List nextFields = config['fields'] ?? [];

            for (var value in values) {
              localMap[value] = List<String>.from(nextFields);

              log("   🔗 Chain mapping:");
              log("      If '$value' → show $nextFields");
            }
          }
        }

        chainMap[id] = localMap;
      }
    }

   // 🔥 BUILD DEPENDENCY MAP
chainMap.forEach((parentId, valueMap) {
  for (var childList in valueMap.values) {
    for (var childId in childList) {
      dependencyMap.putIfAbsent(parentId, () => {});
      dependencyMap[parentId]!.add(childId);
    }
  }
}); 
    log("✅ SurveyEngine processing completed");
    log("📊 Fields: ${fieldMap.length}");
    log("🔗 Chain groups: ${chainMap.length}");
  }
    
 

bool isDependentField(String parentId, String childId) {
  final children = dependencyMap[parentId] ?? {};
  return children.contains(childId);
}
  /// ================================
  /// GET FIELD INFO
  /// ================================
  Map<String, dynamic>? getField(String id) {
    return fieldMap[id];
  }

  /// ================================
  /// GET OPTIONS
  /// ================================
  List<String> getOptions(String fieldId) {
    return optionMap[fieldId] ?? [];
  }

  /// ================================
  /// GET NEXT FIELDS (CHAIN LOGIC)
  /// ================================
  List<String> getNextFields(String fieldId, String selectedValue) {
    var result = chainMap[fieldId]?[selectedValue] ?? [];

   
print("FieldId: $fieldId");
print("SelectedValue: $selectedValue");
print("ChainMap for this field: ${chainMap[fieldId]}");
    log("🔍 Chain lookup:");
    log("   Field: $fieldId");
    log("   Selected: $selectedValue");
    log("   Next fields: $result");

    return result;
  }

// Set<String> getInitialFields() {
//   return raw['fields']
//       .where((f) =>
//           f['configs']?['chainConfigs'] == null ||
//           (f['configs']?['chainConfigs'] is List &&
//               (f['configs']['chainConfigs'] as List).isEmpty))
//       .map<String>((f) => f['id'].toString())
//       .toSet();
// }
Set<String> getInitialFields() {
  Set<String> allFields = fieldMap.keys.toSet();

  Set<String> dependentFields = {};

  dependencyMap.forEach((parent, children) {
    dependentFields.addAll(children);
  });

  return allFields.difference(dependentFields);
}

  /// ================================
  /// DEBUG FULL STATE
  /// ================================
  void debugDump() {
    log("============== SURVEY ENGINE DUMP ==============");

    log("FIELDS:");
    fieldMap.forEach((k, v) {
      log("$k → ${v['label']} (${v['type']})");
    });

    log("OPTIONS:");
    optionMap.forEach((k, v) {
      log("$k → $v");
    });

    log("CHAINS:");
    chainMap.forEach((k, v) {
      log("$k → $v");
    });

    log("===============================================");
  }
}