import 'package:flutter/material.dart';
import 'package:rive/rive.dart';
import 'dart:async';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  // VARIABLES PARA LA UI Y ANIMACIONES
  bool _isLoading = false; // Controla el estado de carga del botón
  int _rating = 0; // Almacena la calificación actual (0-5 estrellas)
  bool _hasRated = false; // Indica si el usuario ya ha calificado

  // CONTROLADORES DE ANIMACIÓN RIVE
  StateMachineController? controller; // Controlador principal
  SMITrigger? trigSuccess; // Disparador para animación de éxito
  SMITrigger? trigFail; // Disparador para animación de fallo
  SMINumber? numLook; // Controla la dirección de la mirada (0-100)

  // MÉTODO QUE SE EJECUTA AL SELECCIONAR UNA ESTRELLA
  void _onRatingChanged(int rating) {
    if (_isLoading) return;
    setState(() {
      _rating = rating;
      // Calcula la posición de la mirada basada en la estrella seleccionada
      if (numLook != null) {
        // Calculamos la posición de manera proporcional
        double lookValue = ((rating - 1) / 4) * 100; // Convierte 1-5 a 0-100
        numLook!.value = lookValue;
      }
    });
  }

  // MÉTODO PRINCIPAL QUE SE EJECUTA AL PRESIONAR RATE NOW
  Future<void> _onRate() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _hasRated = true;
    });

    //delay para la animación
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    // Animación según cuantas estrellas se dieron
    if (_rating >= 3) {
      trigSuccess?.fire(); // Feliz con 3+ estrellas
    } else {
      trigFail?.fire(); // Triste con menos de 3 estrellas
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    // Inicialmente el personaje mira al centro
    // ⚠️ Este bloque ya NO es necesario porque movimos la inicialización a onInit
    // Future.delayed(Duration.zero, () {
    //   numLook?.value = 50.0;
    // });
  }

  @override
  void dispose() {
    controller?.dispose(); // Libera el controlador de Rive
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // CONTENEDOR PARA LA ANIMACIÓN RIVE
                SizedBox(
                  width: size.width,
                  height: 200,
                  child: RiveAnimation.asset(
                    'assets/3645-7621-remix-of-login-machine.riv',
                    stateMachines: const ["Login Machine"],
                    onInit: (artboard) {
                      controller = StateMachineController.fromArtboard(
                        artboard,
                        "Login Machine",
                      );
                      if (controller == null) return;
                      artboard.addController(controller!);

                      // CONECTA LAS VARIABLES DE FLUTTER CON LAS DE RIVE:
                      trigSuccess = controller!.findSMI<SMITrigger>(
                        'trigSuccess',
                      );
                      trigFail = controller!.findSMI<SMITrigger>('trigFail');
                      numLook = controller!.findSMI<SMINumber>('numLook');

                      // 👇 Inicializa la mirada al centro una vez que el controlador está listo
                      if (numLook != null) {
                        numLook!.value = 50.0;
                      }
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // TÍTULO Y PREGUNTA
                const Text(
                  "¿Que tanto te gusta el Profe?",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // ESTRELLAS DE RATING
                RatingBar.builder(
                  initialRating: _rating.toDouble(),
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: false,
                  itemCount: 5,
                  glow: false,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) =>
                      const Icon(Icons.star, color: Colors.amber, size: 40),
                  onRatingUpdate: (rating) {
                    _onRatingChanged(rating.toInt());
                  },
                ),
                const SizedBox(height: 30),

                // BOTONES DE ACCIÓN
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // BOTÓN "NO THANKS"
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              setState(() {
                                _hasRated = true;
                                trigFail?.fire();
                              });
                            },
                      child: const Text(
                        "No gracias",
                        style: TextStyle(color: Colors.black, fontSize: 20),
                      ),
                    ),

                    // BOTÓN "RATE NOW"
                    MaterialButton(
                      height: 50,
                      minWidth: 120,
                      color: Colors.purple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onPressed: (_rating > 0 && !_isLoading) ? _onRate : null,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              "Califcar ahora! :)",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
