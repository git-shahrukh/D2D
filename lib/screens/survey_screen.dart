// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:geolocator/geolocator.dart';

// import '../services/api_service.dart';
// import '../utils/survey_field_registry.dart';
// import '../utils/debug_logger.dart';

// class SurveyScreen extends StatefulWidget {
//   @override
//   State<SurveyScreen> createState() => _SurveyScreenState();
// }

// class _SurveyScreenState extends State<SurveyScreen> {
//   final Map<String, String> formData = {};
//   final Map<String, File?> fileData = {};
//   final TextEditingController dateController = TextEditingController();
// final TextEditingController teamController = TextEditingController();
//   bool isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _getLocation();
//   }

//   Future<void> _getLocation() async {
//     final permission = await Geolocator.requestPermission();
//     if (permission == LocationPermission.denied) return;

//     final pos = await Geolocator.getCurrentPosition();

//     formData[SurveyFieldRegistry.getKey("Latitude")!] = pos.latitude.toString();
//     formData[SurveyFieldRegistry.getKey("Longitude")!] = pos.longitude.toString();

//     setState(() {});
//   }

//   Future<void> _pickImage(String label) async {
//   showModalBottomSheet(
//     context: context,
//     builder: (_) {
//       return SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ListTile(
//               leading: Icon(Icons.camera_alt),
//               title: Text("Camera"),
//               onTap: () {
//                 Navigator.pop(context);
//                 _getImage(label, ImageSource.camera);
//               },
//             ),
//             ListTile(
//               leading: Icon(Icons.photo),
//               title: Text("Gallery"),
//               onTap: () {
//                 Navigator.pop(context);
//                 _getImage(label, ImageSource.gallery);
//               },
//             ),
//           ],
//         ),
//       );
//     },
//   );
// }

// Future<void> _getImage(String label, ImageSource source) async {
//   try {
//     final picked = await ImagePicker().pickImage(
//       source: source,
//       imageQuality: 70, // compress image
//     );

//     if (picked == null) {
//       print("❌ No image selected");
//       return;
//     }

//     print("✅ Image selected: ${picked.path}");

//     final key = SurveyFieldRegistry.getKey(label);
//     if (key == null) {
//       DebugLogger.log("IMAGE KEY ERROR", label);
//       return;
//     }

//     fileData[key] = File(picked.path);

//     setState(() {});
//   } catch (e) {
//     print("❌ Image error: $e");
//   }
// }
//   Future<void> submitSurvey() async {
//     setState(() => isLoading = true);

//     // formData[SurveyFieldRegistry.getKey("Date")!] =
//     //     DateTime.now().toIso8601String();

//     // formData[SurveyFieldRegistry.getKey("Team ID")!] = "TEAM_001";

//     DebugLogger.log("FORM DATA", formData);
//     DebugLogger.log("FILE DATA", fileData.map((k, v) => MapEntry(k, v?.path)));

//     try {
//       final response = await ApiService.postMultipart(
//         "/api/v1.0/records/7e661556-2f6b-42ac-9f4d-e856f810981e/create",
//         formData,
//         fileData,
//       );

//       DebugLogger.log("API RESPONSE", response);

//       setState(() => isLoading = false);

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(response["message"] ?? "Done")),
//       );

//       if (response["success"] == true) {
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       setState(() => isLoading = false);

//       DebugLogger.log("ERROR", e);

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }
//   }

//   Widget textInput(String label) {
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 6),
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 12),
//         child: TextField(
//           decoration: InputDecoration(labelText: label, border: InputBorder.none),
//           onChanged: (v) {
//             final key = SurveyFieldRegistry.getKey(label);
//             if (key != null) formData[key] = v;
//           },
//         ),
//       ),
//     );
//   }

//   Widget imageButton(String label) {
//     return ElevatedButton.icon(
//       onPressed: () => _pickImage(label),
//       icon: Icon(Icons.camera_alt),
//       label: Text(label),
//     );
//   }

// Widget dateInput(String label) {
//   return Card(
//     margin: EdgeInsets.symmetric(vertical: 6),
//     child: Padding(
//       padding: EdgeInsets.symmetric(horizontal: 12),
//       child: TextField(
//         controller: dateController,
//         readOnly: true,
//         decoration: InputDecoration(
//           labelText: label,
//           border: InputBorder.none,
//           suffixIcon: Icon(Icons.calendar_today),
//         ),
//         onTap: () async {
//           DateTime? pickedDate = await showDatePicker(
//             context: context,
//             initialDate: DateTime.now(),
//             firstDate: DateTime(2020),
//             lastDate: DateTime(2100),
//           );

//           if (pickedDate != null) {
//             dateController.text =
//                 pickedDate.toIso8601String().split("T")[0];

//             final key = SurveyFieldRegistry.getKey(label);
//             if (key != null) {
//               formData[key] = pickedDate.toIso8601String();
//             }
//           }
//         },
//       ),
//     ),
//   );
// }

// Widget teamInput(String label) {
//   return Card(
//     margin: EdgeInsets.symmetric(vertical: 6),
//     child: Padding(
//       padding: EdgeInsets.symmetric(horizontal: 12),
//       child: TextField(
//         controller: teamController,
//         decoration: InputDecoration(
//           labelText: label,
//           border: InputBorder.none,
//         ),
//         onChanged: (v) {
//           final key = SurveyFieldRegistry.getKey(label);
//           if (key != null) {
//             formData[key] = v;
//           }
//         },
//       ),
//     ),
//   );
// }

// Widget teamDropdown() {
//   List<String> teams = ["TEAM_001", "TEAM_002", "TEAM_003"];

//   return DropdownButtonFormField<String>(
//     decoration: InputDecoration(labelText: "Team ID"),
//     items: teams.map((team) {
//       return DropdownMenuItem(value: team, child: Text(team));
//     }).toList(),
//     onChanged: (value) {
//       final key = SurveyFieldRegistry.getKey("Team ID");
//       if (key != null && value != null) {
//         formData[key] = value;
//       }
//     },
//   );
// }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Survey Form")),

//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: ListView(
//           children: [
//             textInput("Name of Surveyor"),
//             textInput("Name of Owner"),
//             textInput("Name of Connection holder"),
//             textInput("ID TYPE"),
//             dateInput("Date"),
// teamInput("Team ID"),
//             textInput("ID No"),
//             textInput("Mobile no"),
//             textInput("Ward No"),
//             textInput("Address"),

//             SizedBox(height: 20),

//             Text("📍 Location Auto Captured"),

//             SizedBox(height: 10),

//             imageButton("Photo of ID of user"),
//             imageButton("Photo of Property"),
//             imageButton("Consumer Signature"),

//             SizedBox(height: 20),

//             ElevatedButton(
//               onPressed: isLoading ? null : submitSurvey,
//               child: isLoading
//                   ? CircularProgressIndicator(color: Colors.white)
//                   : Text("Submit Survey"),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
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
import 'survey_engine.dart';
import 'package:path_provider/path_provider.dart';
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

  String selectedOwnerType = "yes";
  String? hscAvailability;
  Position? currentPosition;
  /// Dropdown Data (later from API)
  List<String> teams = ["TEAM_001", "TEAM_002"];
  List<String> surveyors = ["Shahrukh Shaikh", "Test","Amol"];
  List<String> wards = ["WD-1", "WD-2", "WD-3"];

  void saveData(String label, String value) {
    final key = SurveyFieldRegistry.getKey(label);
     print("LABEL='$label' KEY=$key VALUE=$value");
    if (key != null) formData[key] = value;
  }
  void saveFile(String label,  dynamic file ) {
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
  List<Widget> ownerFields() {
    if (selectedOwnerType == "yes") {
      return [
        DropdownInput(
          label: "ID TYPE",
          options: ["PAN", "Aadhar"],
          onChanged: (v) => saveData("ID TYPE", v!),
        ),
        TextInput(label: "ID No", onChanged: (v) => saveData("ID No", v)),
      ];
    } else {
      return [
        TextInput(label: "Name of Connection holder", onChanged: (v) => saveData("Name of Connection holder", v)),
        DropdownInput(
          label: "ID TYPE",
          options: ["PAN", "Aadhar"],
          onChanged: (v) => saveData("ID TYPE", v!),
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Survey Form")),

      body: ListView(
        padding: EdgeInsets.all(16),
        children: [

          /// SECTION 1
          FormSection(
            title: "Basic Info",
            children: [
              DateInput(
                label: "Date",
                controller: dateController,
                onDateSelected: (date) {
                  saveData("Date", date.toIso8601String());
                },
              ),
              DropdownInput(
                label: "Team ID",
                options: teams,
                onChanged: (v) => saveData("Team ID", v!),
              ),
              DropdownInput(
                label: "Name of Surveyor",
                options: surveyors,
                onChanged: (v) => saveData("Name of Surveyor", v!),
              ),
               TextInput(label: "Mobile no",keyboardType: TextInputType.phone, onChanged: (v) => saveData("Mobile no", v)),
            ],
          ),

          /// SECTION 2
          FormSection(
            title: "Property Details",
            children: [
              DropdownInput(
                label: "Ward No",
                options: wards,
                onChanged: (v) => saveData("Ward No", v!),
              ),
              TextInput(label: "Property ID", onChanged: (v) => saveData("Property ID", v)),
              TextInput(label: "Name of Owner", onChanged: (v) => saveData("Name of Owner", v)),
            ],
          ),

          /// SECTION 3
          FormSection(
            title: "Owner Registered?",
            children: [
              Row(
                children: [
                  Expanded(
                    child: RadioListTile(
                      title: Text("Yes"),
                      value: "yes",
                      groupValue: selectedOwnerType,
                      onChanged: (v) => setState(() => selectedOwnerType = v.toString()),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile(
                      title: Text("No"),
                      value: "no",
                      groupValue: selectedOwnerType,
                      onChanged: (v) => setState(() => selectedOwnerType = v.toString()),
                    ),
                  ),
                ],
              ),
              ...ownerFields(),
            ],
          ),

          /// SECTION 4
          FormSection(
            title: "Water Supply Q&A",
            children: [
              DropdownInput(
                label: "Connection Type",
                options: ["Individual", "Bulk"],
                onChanged: (v) => saveData("Connection Type", v!),
              ),
              TextInput(label: "Nos of Users", onChanged: (v) => saveData("Nos of Users", v)),
              TextInput(label: "Demand In Litters", onChanged: (v) => saveData("Demand", v)),
            ],
          ),
          DropdownInput(
  label: "Source of Water Supply",
  options: ["Municipal", "Private"],
  onChanged: (v) => saveData("Source of Water Supply", v!),
),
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
// ImagePickerField(
//   label: "Consumer Signature",
//   file: fileData[SurveyFieldRegistry.getKey("Consumer Signature")],
//   onImageSelected: (file) {
//     saveFile("Consumer Signature", file);
//     setState(() {});
//   },
// ),
SignatureField(
  label: "Consumer Signature",
  onSaved: (data) {
    saveFile("Consumer Signature", data);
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