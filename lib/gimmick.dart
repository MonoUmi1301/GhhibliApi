import 'package:flutter/material.dart';
import 'dart:math';
import 'ghibliapi.dart';
import 'package:firebase_auth/firebase_auth.dart'; // เพิ่มตัวนี้
import 'package:cloud_firestore/cloud_firestore.dart'; // เพิ่มตัวนี้

class GhibliGimmickPage extends StatefulWidget {
  final List<GhibliFilm> allFilms;
  const GhibliGimmickPage({super.key, required this.allFilms});

  @override
  State<GhibliGimmickPage> createState() => _GhibliGimmickPageState();
}

class _GhibliGimmickPageState extends State<GhibliGimmickPage> {
  final Random _random = Random();
  int? _quizCorrectIndex;
  int? _quizPlayerAnswer;
  List<GhibliFilm> _quizOptions = [];
  int _quizScore = 0; // ตัวแปรคะแนนคือตัวนี้
  int _quizCount = 0;
  final int _maxQuiz = 10;

  @override
  void initState() {
    super.initState();
    if (widget.allFilms.isNotEmpty) _startNewQuiz();
  }

  void _startNewQuiz() {
    if (widget.allFilms.length < 4) return;
    setState(() {
      _quizPlayerAnswer = null;
      List<GhibliFilm> shuffled = List.from(widget.allFilms)..shuffle(_random);
      _quizOptions = shuffled.take(4).toList();
      _quizCorrectIndex = _random.nextInt(4);
    });
  }

  void _answerQuiz(int index) {
    if (_quizPlayerAnswer != null) return;
    setState(() {
      _quizPlayerAnswer = index;
      _quizCount++;
      if (index == _quizCorrectIndex) _quizScore++;
    });

    if (_quizCount >= _maxQuiz) {
      Future.delayed(const Duration(milliseconds: 800), _showResult);
    }
  }

  void _showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("จบเกม!"),
        content: Text("คุณได้คะแนนทั้งหมด: $_quizScore คะแนน"), // แก้จาก score เป็น _quizScore
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              _saveGameScore(_quizScore); // แก้จาก score เป็น _quizScore
              Navigator.of(context).pop(); // ปิด Dialog
              setState(() { // รีเซ็ตเกมเผื่อเล่นใหม่
                _quizCount = 0;
                _quizScore = 0;
                _startNewQuiz();
              });
            },
            child: const Text("บันทึกคะแนนและปิด"),
          ),
        ],
      ),
    );
  }

  // ฟังก์ชันบันทึกคะแนน (รวมให้เหลืออันเดียวและแก้ Error แล้ว)
  void _saveGameScore(int finalScore) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('scores').add({
          'userId': user.uid,
          'email': user.email,
          'score': finalScore,
          'playedAt': FieldValue.serverTimestamp(),
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("บันทึกคะแนนลง Firebase สำเร็จ!")),
        );
      } catch (e) {
        print("Error saving score: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.allFilms.isEmpty) return const Center(child: CircularProgressIndicator());
    
    // ป้องกัน Error กรณีลิสต์ยังโหลดไม่เสร็จ
    if (_quizOptions.isEmpty) return const Center(child: CircularProgressIndicator());
    
    final correctFilm = _quizOptions[_quizCorrectIndex!];

    return Scaffold(
      appBar: AppBar(title: Text("ทายชื่อหนัง ($_quizCount/$_maxQuiz)")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: Image.network(correctFilm.banner, height: 200, width: double.infinity, fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),
            ...List.generate(4, (index) {
              final isCorrect = index == _quizCorrectIndex;
              final isSelected = index == _quizPlayerAnswer;
              Color? btnColor;
              if (_quizPlayerAnswer != null) {
                if (isCorrect) btnColor = Colors.green;
                else if (isSelected) btnColor = Colors.red;
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: btnColor),
                    onPressed: () => _answerQuiz(index),
                    child: Text(_quizOptions[index].title),
                  ),
                ),
              );
            }),
            if (_quizPlayerAnswer != null && _quizCount < _maxQuiz)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ElevatedButton(
                  onPressed: _startNewQuiz, 
                  child: const Text("ข้อถัดไป")
                ),
              ),
          ],
        ),
      ),
    );
  }
}