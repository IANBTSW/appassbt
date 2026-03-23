import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:appcombt/services/disabili_service.dart';
import 'package:intl/intl.dart';

class DisabiliScreen extends StatefulWidget {
  @override
  _DisabiliScreenState createState() => _DisabiliScreenState();
}

class _DisabiliScreenState extends State<DisabiliScreen> {
  final controller = TextEditingController();

  Map<String, dynamic>? resData;
  bool isLoading = false;

  // ✅ FORMATTA DATA ITALIANA
  String formattaData(String? data) {
    if (data == null || data.isEmpty) return "";

    try {
      final parsed = DateTime.parse(data);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (e) {
      return data; // fallback se formato non valido
    }
  }

  String formattaDataSmart(String? data) {
    if (data == null || data.isEmpty) return "";

    try {
      final parsed = DateTime.parse(data);
      final now = DateTime.now();

      final formatted = DateFormat('dd/MM/yyyy').format(parsed);

      final diff = parsed.difference(now).inDays;

      if (diff > 1) {
        return "Valido fino al: $formatted (tra $diff giorni)";
      } else if (diff == 1) {
        return "Valido fino al: $formatted (domani)";
      } else if (diff == 0) {
        return "Valido fino al: $formatted (oggi)";
      } else {
        return "Scaduto il: $formatted";
      }
    } catch (e) {
      return data;
    }
  }

  Color getDataColor(String? data) {
    if (data == null || data.isEmpty) return Colors.black;

    try {
      final parsed = DateTime.parse(data);
      final now = DateTime.now();

      final diff = parsed.difference(now).inDays;

      if (diff > 2) return Colors.green;
      if (diff >= 0) return Colors.orange;
      return Colors.red;
    } catch (e) {
      return Colors.black;
    }
  }

  void controlla() async {
    final codice = controller.text.trim();
    if (codice.isEmpty) return;

    setState(() {
      isLoading = true;
      resData = null;
    });

    try {
      final res = await DisabiliService.checkTarga(codice);

      HapticFeedback.mediumImpact();

      setState(() {
        resData = res;
        isLoading = false;
      });
    } catch (e) {
      HapticFeedback.heavyImpact();

      setState(() {
        resData = {
          "found": false,
          "messaggio": "Errore di connessione"
        };
        isLoading = false;
      });
    }
  }

  Widget buildRisultato() {
    if (resData == null) return SizedBox();

    final found = resData!["found"] == true;

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.only(top: 30),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: found
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: found ? Colors.green : Colors.red,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            found ? Icons.accessible : Icons.error,
            color: found ? Colors.green : Colors.red,
            size: 30,
          ),
          SizedBox(width: 15),
          Expanded(
            child: found
                ? RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 18,
                        color: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.color,
                      ),
                      children: [
                        TextSpan(
                          text: "${formattaDataSmart(resData!["valore"])}\n\n",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: getDataColor(resData!["valore"]),
                          ),
                        ),
                        TextSpan(
                          text: "NOTE: ",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: "${resData!["note"] ?? ""}",
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  )
                : Text(
                    resData!["messaggio"] ?? "Errore",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text("Controllo Disabili"),
        centerTitle: true,
        elevation: 2,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              // INPUT
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: "Inserisci numero tagliando",
                  prefixIcon: Icon(Icons.confirmation_number),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.clear),
                    onPressed: () {
                      controller.clear();
                      setState(() => resData = null);
                    },
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Colors.grey.shade900
                      : Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 20),

              // BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : controlla,
                  icon: Icon(Icons.search),
                  label: isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text("Verifica"),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              // RISULTATO
              buildRisultato(),
            ],
          ),
        ),
      ),
    );
  }
}