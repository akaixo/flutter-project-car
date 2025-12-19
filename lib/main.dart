import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class EnemyCar {
  double y;
  double x;
  String asset;

  EnemyCar({required this.y, required this.x, required this.asset});
}

class _GamePageState extends State<GamePage>
    with SingleTickerProviderStateMixin {
  bool isStarted = false;
  bool isGameOver = false;

  final double leftLaneX = 80;
  final double rightLaneX = 220;
  bool isLeftLane = true;

  final double playerY = 520;

  Timer? gameTimer;
  Timer? timeTimer;

  int currentTime = 0;
  int bestTime = 0;

  final Random random = Random();
  List<EnemyCar> enemies = [];

  late AnimationController explosionController;

  final List<String> enemyAssets = [
    "assets/images/kia_k7.png",
    "assets/images/kia_morning.png",
    "assets/images/hyundai_palisade.png",
    "assets/images/lexus_es.png",
    "assets/images/lexus_lx.png",
    "assets/images/chevrolet_spark.png",
  ];

  @override
  void initState() {
    super.initState();
    explosionController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );
  }

  void startGame() {
    setState(() {
      isStarted = true;
      isGameOver = false;
      currentTime = 0;
      enemies.clear();
      isLeftLane = true;
    });

    timeTimer = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() => currentTime++);
    });

    Future.delayed(Duration(seconds: 3), () {
      gameTimer = Timer.periodic( Duration(milliseconds: 16), (_) {
        updateGame();
      });
    });
  }

  void updateGame() {
    setState(() {
      if (enemies.isEmpty || enemies.last.y > 180) {
        enemies.add(
          EnemyCar(
            y: -150,
            x: random.nextBool() ? leftLaneX : rightLaneX,
            asset: enemyAssets[random.nextInt(enemyAssets.length)],
          ),
        );
      }

      for (var cars in enemies) {
        cars.y += 4;
      }

      for (var cars in enemies) {
        if ((cars.y - playerY).abs() < 90 &&
            cars.x == (isLeftLane ? leftLaneX : rightLaneX)) {
          gameOver();
        }
      }
    });
  }

  void gameOver() {
    gameTimer?.cancel();
    timeTimer?.cancel();

    explosionController.forward(from: 0);

    setState(() {
      isGameOver = true;
      if (currentTime > bestTime) bestTime = currentTime;
    });
  }

  void restartGame() {
    setState(() {
      isStarted = false;
      isGameOver = false;
    });
  }

  void moveLeft() {
    setState(() => isLeftLane = true);
  }

  void moveRight() {
    setState(() => isLeftLane = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("assets/images/maps.jpg", fit: BoxFit.cover),
          ),

          for (var cars in enemies)
            Positioned(
              top: cars.y,
              left: cars.x,
              child: Image.asset(cars.asset, width: 130),
            ),

          Positioned(
            top: playerY,
            left: isLeftLane ? leftLaneX : rightLaneX,
            child: Image.asset("assets/images/kia_k5.png", width: 140),
          ),

          if (isGameOver)
            Positioned(
              top: playerY - 30,
              left: isLeftLane ? leftLaneX - 20 : rightLaneX - 20,
              child: ScaleTransition(
                scale: Tween(begin: 0.5, end: 1.8)
                    .animate(explosionController),
                child: Image.asset(
                  "assets/images/explosion.png",
                  width: 170,
                  height: 100,
                )
              ),
            ),

          if (!isStarted || isGameOver)
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.7)),
            ),

          if (isStarted && !isGameOver)
            Positioned(
              top: 40,
              right: 20,
              child: Text(
                "Time: $currentTime",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
            ),

          Positioned(
            top: 40,
            left: 20,
            child: Text(
              "Best: $bestTime",
              style: TextStyle(
                  color: Colors.orange,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
          ),

          if (!isStarted || isGameOver)
            Positioned(
              bottom: 170,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 70,
                    backgroundImage: AssetImage(
                        "assets/images/avatar.jpg")
                  ),
                  SizedBox(height: 10),
                  Text("akai.xo", style: TextStyle(
                        color: Colors.orange,
                        fontSize: 33,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 300),
                  GestureDetector(
                    onTap: isGameOver ? restartGame : startGame,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Text(
                        isGameOver ? "Restart" : "Start",
                        style: TextStyle(
                          fontSize: 33,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (isStarted && !isGameOver)
            Positioned(
              bottom: 170,
              left: 100,
              child: GestureDetector(
                onTap: moveLeft,
                child: controlButton(Icons.arrow_circle_left),
              ),
            ),

          if (isStarted && !isGameOver)
            Positioned(
              bottom: 170,
              right: 100,
              child: GestureDetector(
                onTap: moveRight,
                child: controlButton(Icons.arrow_circle_right),
              ),
            ),
        ],
      ),
    );
  }

  Widget controlButton(IconData icon) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.orange,
        borderRadius: BorderRadius.circular(60),
      ),
      child: Icon(icon, size: 60, color: Colors.blueGrey),
    );
  }

  @override
  void dispose() {
    explosionController.dispose();
    super.dispose();
  }
}