import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:appcombt/services/ztl_service.dart';
import 'package:appcombt/screens/targa_scanner.dart';

class ZtlScreen extends StatefulWidget {
  @override
  _ZtlScreenState createState() => _ZtlScreenState();
}

class _ZtlScreenState extends State<ZtlScreen> {
  final controller = TextEditingController();
  Map<String, dynamic>? resData;
  bool isLoading = false;

  void controlla() async {
    final targa = controller.text.trim();
    if (targa.isEmpty) return;

    setState(() {
      isLoading = true;
      resData = null;
    });

    try {
      final res = await ZtlService.checkTarga(targa);

      // 🔊 feedback vibrazione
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
            found ? Icons.check_circle : Icons.error,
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
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      children: [
                        TextSpan(
                          text: "${resData!["valore"] ?? ""}\n\n",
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

  void scanTarga() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TargaScanner()),
    );

    if (result != null) {
      controller.text = result;

      // 🔥 auto verifica
      controlla();
    }
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text("Controllo ZTL"),
        centerTitle: true,
        elevation: 2,
        actions: [
          IconButton(
            icon: Icon(Icons.camera_alt),
            onPressed: scanTarga,
          ),
        ],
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
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: "Inserisci targa",
                  prefixIcon: Icon(Icons.directions_car),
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