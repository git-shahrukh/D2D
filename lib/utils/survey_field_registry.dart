class SurveyFieldRegistry {
  static const Map<String, String> fields = {
    "Date": "870cf1aa-4f22-4a1d-904a-a4145c27cf1d",
    "Team ID": "18a86d7a-e0a0-4033-b77b-5042215f2389",
    "Name of Surveyor": "8e56f1d7-b175-4d99-b66a-7613754a8c53",
    "Name of Owner": "13ee154d-99e4-4fad-82f3-8bfd72a94444",
    "Name of Connection holder": "ebae3e94-1c27-42cb-8838-3fa2173d8ffd",
    "ID TYPE": "b66e9643-3608-444a-b33d-eee3d1fdd437",
    "ID No": "39f1a70c-b906-4cf0-b2c8-6b94279283ad",
    "Mobile no": "9302f23f-c6b0-4d4f-aa9d-1fc8ea29e07a",
    "Ward No": "b65fa529-4eda-41b8-bfc7-041a08a612c8",
    "Address": "b07d3ab9-7264-4633-a2bd-ca65442ae04c",
    "Bulk Demand":"34d5a0ee-3bdd-486f-9d1b-c7be8a87637e",
    "Nos of Users":"56a40eed-b5ad-48ec-83b8-26ad6ac3ac4e",
    "Name": "ca995838-ca40-4709-9dbe-8ea2989854cd",
"Demand": "0f6ad03a-0a16-4453-a81c-7c8feca91994",
    "Connection Type":"348bb53f-6ebe-40fc-83fc-12e7d582989b",
    "Latitude": "4f476bd8-a5ee-45e2-a207-528b7ae4c9eb",
    "Longitude": "cc87625b-430e-4d8d-82ef-121ae8946598",
    "Photo of ID of user": "e359ff49-107c-408b-bfae-8d0510bb6702",
    "Photo of Property": "82ade5dc-f004-4ca0-8aec-60b4a1b7aea5",
    "Consumer Signature": "19717d34-618b-4e62-b760-c9617130f796",
  };

  static String? getKey(String label) => fields[label];
}