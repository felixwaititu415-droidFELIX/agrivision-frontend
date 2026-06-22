import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AskAgronomistScreen
    extends StatefulWidget {

  final String crop;
  final String location;

  const AskAgronomistScreen({
    super.key,
    required this.crop,
    required this.location,
  });

  @override
  State<AskAgronomistScreen>
      createState() =>
          _AskAgronomistScreenState();
}

class _AskAgronomistScreenState
    extends State<AskAgronomistScreen> {

  final TextEditingController
      questionController =
          TextEditingController();

  bool loading = false;

  String answer = "";

  Future<void> askAI() async {

    if (
      questionController.text
          .trim()
          .isEmpty
    ) {
      return;
    }

    setState(() {
      loading = true;
      answer = "";
    });

    try {

      final result =
          await ApiService
              .askAgronomist(

        questionController.text,

        widget.crop,

        widget.location,

      );

      setState(() {
        answer = result;
      });

    } catch (e) {

      setState(() {
        answer =
            "Error: ${e.toString()}";
      });

    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "🤖 Ask Agronomist",
        ),
      ),

      body: Padding(

        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(

          children: [

            Card(
              child: ListTile(
                leading:
                    const Icon(
                  Icons.grass,
                ),

                title: Text(
                  widget.crop,
                ),

                subtitle: Text(
                  widget.location,
                ),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            TextField(

              controller:
                  questionController,

              maxLines: 4,

              decoration:
                  const InputDecoration(

                hintText:
                    "Ask anything about your crops...",

                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            SizedBox(

              width:
                  double.infinity,

              child:
                  ElevatedButton(

                onPressed:
                    loading
                        ? null
                        : askAI,

                child: loading

                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )

                    : const Text(
                        "ASK",
                      ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            Expanded(

              child:
                  SingleChildScrollView(

                child: Card(

                  child: Padding(

                    padding:
                        const EdgeInsets
                            .all(16),

                    child: Text(

                      answer.isEmpty

                          ? "Ask a farming question to get AI advice."

                          : answer,

                      style:
                          const TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}