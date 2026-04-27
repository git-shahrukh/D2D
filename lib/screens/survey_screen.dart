
import 'package:flutter/material.dart';
import '../widgets/text_input.dart';
import '../widgets/dropdown_input.dart';
import '../widgets/date_input.dart';
import '../widgets/form_section.dart';
import '../utils/survey_field_registry.dart';
import '../widgets/image_picker_field.dart';
import 'dart:io';
import '../services/api_service.dart';
import 'package:geolocator/geolocator.dart';
import '../widgets/yes_no_field.dart';
import '../screens/login_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import '../screens/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';
import '../widgets/signature_field.dart';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

import '../form_engine/survey_engine.dart';
import 'dart:convert';

class SurveyScreen extends StatefulWidget {
  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
 
}

class _SurveyScreenState extends State<SurveyScreen> {

  LatLng selectedLocation = LatLng(15.2993, 74.1240);
  GoogleMapController? mapController;
  String address = "";
  final Map<String, String> formData = {};
  final TextEditingController dateController = TextEditingController();
  final Map<String, File?> fileData = {};
  late SurveyEngine engine;
bool engineReady = false;
  bool isLoading = false;
Set<String> visibleFieldIds = {};
  String selectedOwnerType = "yes";
  String? hscAvailability;
  Position? currentPosition;
  String? selectedConnectionType;
  String? selectedBulkCategory;
  

  void saveData(String label, String value) {
    final key = SurveyFieldRegistry.getKey(label);
     print("LABEL='$label' KEY=$key VALUE=$value");
    if (key != null) formData[key] = value;
  }
  void saveDynamicData(String fieldId, String value) {
  print("DYNAMIC SAVE → $fieldId = $value");
  formData[fieldId] = value;
}
  void saveFile(String label,  dynamic file ) async {
  final key = SurveyFieldRegistry.getKey(label);
     if (key == null) return;

   if (file is Uint8List) {
    // signature case
    final converted = await convertSignature(file);
    fileData[key] = converted;
  } 
  else {
    fileData[key] = file;
  }
}

@override
  void initState() {
    super.initState();
   _setCurrentLocation(); // call it here
   loadSurveyEngine();
  }

Future<void> loadSurveyEngine() async {
  try {
    final data = await ApiService.get(
      "/api/v1.0/fields/lists?block_id={7e661556-2f6b-42ac-9f4d-e856f810981e}"
    );

    engine = SurveyEngine(data);
    engine.process();

    engine.debugDump();

    setState(() {
      engineReady = true;
     
      // ✅ SHOW ROOT FIELDS (important)
  visibleFieldIds = engine.getInitialFields();});

    print("✅ Survey Engine Ready");
  } catch (e) {
    print("❌ Engine Load Failed: $e");
  }
}


Future<void> _setCurrentLocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) return;

  LocationPermission permission = await Geolocator.requestPermission();
  if (permission == LocationPermission.denied) return;

  Position pos = await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );

  setState(() {
    selectedLocation = LatLng(pos.latitude, pos.longitude);
  });

  mapController?.animateCamera(
    CameraUpdate.newLatLng(selectedLocation),
  );

  await getAddress(selectedLocation);
}

Widget buildDynamicField(Map field) {
  final fieldId = field['id'];

  switch (field['type']) {

    case 'text':
    case 'number':
  case 'phone': 
      return TextInput(
        label: field['label'],
        // initialValue: formData[fieldId],
        onChanged: (v) => saveDynamicData(fieldId, v),
      );
case 'chain':
  return DropdownInput(
    label: field['label'],
    options: engine.getOptions(fieldId),
    // value: formData[fieldId],
    onChanged: (v) {
      print("@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@");
      print("Field ID: $fieldId");
      print("Selected Value: $v");

      saveDynamicData(fieldId, v!);
     
      final nextFields = engine.getNextFields(fieldId, v);

      print("➡️ Next Fields from Engine: $nextFields");

      setState(() {
        visibleFieldIds.removeWhere(
          (id) => engine.isDependentField(fieldId, id),
        );

        visibleFieldIds.addAll(nextFields);
      });
    },
  );

case 'select':
  return DropdownInput(
    label: field['label'],
    options: engine.getOptions(fieldId),
    onChanged: (v) {
      print("SELECT FIELD → $fieldId = $v");

      //  NO chain logic here
      saveDynamicData(fieldId, v!);
    },
  );

    case 'date':
      return DateInput(
        label: field['label'],
        controller: TextEditingController(),
        onDateSelected: (date) {
          saveDynamicData(fieldId, date.toIso8601String());
        },
      );

    default:
      return SizedBox();
  }
}

void saveFileDynamic(String fieldId, dynamic file) async {
  if (file is Uint8List) {
    final converted = await convertSignature(file);
    fileData[fieldId] = converted;
  } else {
    fileData[fieldId] = file;
  }

  print("FILE SAVED → $fieldId");
}
Future<void> getAddress(LatLng position) async {
  List<Placemark> placemarks =
      await placemarkFromCoordinates(position.latitude, position.longitude);

  final place = placemarks.first;

  setState(() {
    address =
        "${place.street}, ${place.locality}, ${place.administrativeArea}";
  });
}
 
 Future<File> convertSignature(Uint8List data) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/signature.png');
  return await file.writeAsBytes(data);
}
Future<void> submitSurvey() async {
  setState(() => isLoading = true);

  print("========== FORM DATA ==========");
  print(formData);

  print("========== FILE DATA ==========");
  print(fileData.map((k, v) => MapEntry(k, v?.path)));

  try {
    final response = await ApiService.postMultipart(
      "/api/v1.0/records/7e661556-2f6b-42ac-9f4d-e856f810981e/create",
      formData,
      fileData,
    );

    print("========== API RESPONSE ==========");
    print(response);

    setState(() => isLoading = false);

    if (response["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Survey Saved Successfully")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ ${response["message"] ?? "Failed"}"),
        ),
      );
    }
  } catch (e) {
    setState(() => isLoading = false);

    print("ERROR: $e");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("❌ Server Error")),
    );
  }
}
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Survey Form")),

      body: ListView(
        padding: EdgeInsets.all(16),
        children: [


          /// SECTION 
          FormSection(
            title: "Water Supply Q&A",
            children: [
              // DropdownInput(
              //   label: "Connection Type",
              //   options: ["Individual", "Bulk"],
              //   onChanged: (v) => saveData("Connection Type", v!),
               
              // ),
//             DropdownInput(
//   label: "Connection Type",
//   options: ["Individual", "Bulk"],
//   onChanged: (v) {
//     saveData("Connection Type", v!);

//     final fieldId = SurveyFieldRegistry.getKey("Connection Type");

//     if (fieldId != null) {
//       final nextFields = engine.getNextFields(fieldId, v);

//       setState(() {
//         visibleFieldIds.addAll(nextFields);
//       });
//     }
//   }
// ),
              // TextInput(label: "Nos of Users", onChanged: (v) => saveData("Nos of Users", v)),
              // TextInput(label: "Demand In Litters", onChanged: (v) => saveData("Demand", v)),
            ],
          ),

          if (engineReady)
...engine.raw['fields']
    .where((field) => field['status'] == 'active') //  filter
    .map<Widget>((field) {
    if (!visibleFieldIds.contains(field['id'])) {
      return SizedBox();
    }

    return buildDynamicField(field);
  }).toList(),


YesNoField(
  label: "Availability of Municipal HSC",
  value: hscAvailability,
  onChanged: (val) {
    setState(() {
      hscAvailability = val;
    });

    saveData("Availability of Municipal HSC", val);
  },
),
          ImagePickerField(
  label: "Photo of ID of user",
  file: fileData[SurveyFieldRegistry.getKey("Photo of ID of user")],
  onImageSelected: (file) {
    saveFile("Photo of ID of user", file);
    setState(() {});
  },
),

ImagePickerField(
  label: "Photo of Property",
  file: fileData[SurveyFieldRegistry.getKey("Photo of Property")],
  onImageSelected: (file) {
    saveFile("Photo of Property", file);
    setState(() {});
  },
),

SignatureField(
  label: "Consumer Signature",
  onSaved: (data) {
    final fieldId = SurveyFieldRegistry.getKey("Consumer Signature");

    if (fieldId != null) {
      saveFileDynamic(fieldId, data);
    }

    setState(() {});
  },
),
ElevatedButton(
  onPressed: () async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          onSelect: (lat, lng, address) {
            final latKey = SurveyFieldRegistry.getKey("Latitude");
            final lngKey = SurveyFieldRegistry.getKey("Longitude");
            final addrKey = SurveyFieldRegistry.getKey("Address");

            if (latKey != null) formData[latKey] = lat.toString();
            if (lngKey != null) formData[lngKey] = lng.toString();
            if (addrKey != null) formData[addrKey] = address;

            setState(() {});
          },
        ),
      ),
    );
  },
  child: Text("📍 Pick Location on Map"),
),


          SizedBox(height: 20),

          ElevatedButton(
           onPressed: isLoading ? null : submitSurvey,
  child: isLoading
      ? CircularProgressIndicator(color: Colors.white)
      : Text("Submit"),
          )
        ],
      ),
    );
  }
}