import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {

  static const String baseUrl =
    "https://agrivision-backend-hu7i.onrender.com";

  // ==========================
  // GET FARMERS
  // ==========================
  static Future<List<dynamic>>
      getFarmers() async {

    final response = await http.get(
      Uri.parse("$baseUrl/farmers"),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      "Failed to load farmers",
    );
  }

  // ==========================
  // GET MY FARMS
  // ==========================
  static Future<List<dynamic>>
      getMyFarmers() async {

    final prefs =
        await SharedPreferences.getInstance();

    final userId =
        prefs.getString("userId");

    final response = await http.get(
      Uri.parse(
        "$baseUrl/my-farms/$userId",
      ),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      "Failed to load farms",
    );
  }

  // ==========================
  // GET ADVISORY
  // ==========================
  static Future<Map<String, dynamic>>
      getAdvisory(String id) async {

    final response = await http.get(
      Uri.parse(
        "$baseUrl/advisory/$id",
      ),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      "Failed to load advisory",
    );
  }

  // ==========================
  // ADD FARMER
  // ==========================
  static Future<void> addFarmer(
    Map<String, dynamic> farmer,
  ) async {

    final response = await http.post(
      Uri.parse(
        "$baseUrl/farmers",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode(
        farmer,
      ),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Failed to add farmer",
      );
    }
  }

  // ==========================
  // UPDATE FARMER
  // ==========================
  static Future<void> updateFarmer(
    String id,
    Map<String, dynamic> data,
  ) async {

    final response =
        await http.put(

      Uri.parse(
        "$baseUrl/farmers/$id",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode(
        data,
      ),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Failed to update farmer",
      );
    }
  }

  // ==========================
  // UPDATE POLYGON
  // ==========================
  static Future<void>
      updatePolygon(
    String farmerId,
    List<dynamic> points,
  ) async {

    final response =
        await http.post(

      Uri.parse(
        "$baseUrl/farmers/$farmerId/polygon",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({
        "points": points,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Failed to update polygon",
      );
    }
  }

  // ==========================
  // DELETE FARM
  // ==========================
  static Future<void>
      deleteFarmer(
    String id,
  ) async {

    final response =
        await http.delete(

      Uri.parse(
        "$baseUrl/farmers/$id",
      ),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Failed to delete farm",
      );
    }
  }

  // ==========================
  // NDVI HISTORY
  // ==========================
  static Future<Map<String, dynamic>>
      getNdviHistory(
    String farmerId,
  ) async {

    final response =
        await http.get(

      Uri.parse(
        "$baseUrl/ndvi-history/$farmerId",
      ),
    );

    if (response.statusCode == 200) {
      return jsonDecode(
        response.body,
      );
    }

    throw Exception(
      "Failed to load NDVI history",
    );
  }

  // ==========================
  // ASK AGRONOMIST
  // ==========================
  static Future<String>
      askAgronomist(

    String question,

    String crop,

    String location,

  ) async {

    final response =
        await http.post(

      Uri.parse(
        "$baseUrl/ask-agronomist",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({

        "question":
            question,

        "crop":
            crop,

        "location":
            location,

      }),
    );

    if (response.statusCode == 200) {

      return jsonDecode(
        response.body,
      )["answer"];

    }

    throw Exception(
      "Failed to get answer",
    );
  }

  // ==========================
  // LOGIN
  // ==========================
  static Future<Map<String, dynamic>>
      login(
    String email,
    String password,
  ) async {

    final response = await http.post(
      Uri.parse(
        "$baseUrl/login",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(
        response.body,
      );
    }

    throw Exception(
      jsonDecode(
        response.body,
      )["error"],
    );
  }

  // ==========================
  // REGISTER
  // ==========================
  static Future<Map<String, dynamic>>
      register(
    String name,
    String email,
    String password,
  ) async {

    final response = await http.post(
      Uri.parse(
        "$baseUrl/register",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(
        response.body,
      );
    }

    throw Exception(
      jsonDecode(
        response.body,
      )["error"],
    );
  }
}
