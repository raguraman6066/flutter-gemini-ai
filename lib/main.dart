import 'dart:io';
import 'dart:math';

import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:google_generative_ai/google_generative_ai.dart' as gai;
import 'package:image_picker/image_picker.dart';

void main() {
  Gemini.init(apiKey: "AIzaSyBqsF4TgcZWZkm8kb9NqLYsJ0Rt-hZFcrs");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Gemini',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter Gemini'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // AIzaSyBqsF4TgcZWZkm8kb9NqLYsJ0Rt-hZFcrs
  var controller = TextEditingController();
  String? results = "results to be shown here";

  processOfficial() async {
    final content = [gai.Content.text(controller.text)];
    final response = await generativeModel.generateContent(content);

    print(response.text);
    setState(() {
      results = response.text;
    });
  }

  late gai.GenerativeModel generativeModel;
  late ImagePicker imagePicker;
  @override
  void initState() {
    super.initState();
    //official method
    generativeModel = gai.GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: "AIzaSyBqsF4TgcZWZkm8kb9NqLYsJ0Rt-hZFcrs",
    );
    //image picker
    imagePicker = ImagePicker();
  }

  bool imageSelected = false;
  late File selectedImage;
  pickImage() async {
    final XFile? image =
        await imagePicker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      imageSelected = true;
      selectedImage = File(image.path);
      ChatMessage message =
          ChatMessage(user: user, createdAt: DateTime.now(), text: "", medias: [
        ChatMedia(
          url: image.path,
          fileName: image.name,
          type: MediaType.image,
        )
      ]);
      messages.insert(0, message);
      setState(() {
        message;
      });
    }
  }

  ChatUser user = ChatUser(
    id: '1',
    firstName: 'Guest',
    lastName: 'John',
  );
  ChatUser geminiUser = ChatUser(
    id: '2',
    firstName: 'Gemini',
    lastName: 'Pro',
  );
  List<ChatMessage> messages = <ChatMessage>[];
  processInput() {
    String userInput = controller.text;
    controller.clear();
    ChatMessage message = ChatMessage(
      user: user,
      createdAt: DateTime.now(),
      text: userInput,
    );
    messages.insert(0, message);
    setState(() {
      message;
    });

    final gemini = Gemini.instance;
    if (imageSelected) {
      final file = File(selectedImage.path);
      gemini.textAndImage(
          text: userInput, images: [file.readAsBytesSync()]).then((value) {
        final content = value?.content;
        if (content != null && content.parts!.isNotEmpty) {
          final lastPart = content.parts!.last;
          if (lastPart is TextPart) {
            print(lastPart.text);
            results = lastPart.text;
          }
        }

        ChatMessage message = ChatMessage(
          user: geminiUser,
          createdAt: DateTime.now(),
          text: results ?? "no found",
        );

        messages.insert(0, message);
        setState(() {
          messages;
        });
      });
    } else {
      gemini.text(userInput).then((value) {
        print(value?.output);

        results = value?.output!;
        ChatMessage message = ChatMessage(
          user: geminiUser,
          createdAt: DateTime.now(),
          text: results ?? "no found",
        );

        messages.insert(0, message);
        setState(() {
          messages;
        });
      }).catchError((e) => print(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            // Text(results ?? "no results"),
            Expanded(
              child: DashChat(
                currentUser: user,
                onSend: (ChatMessage m) {},
                messages: messages,
                readOnly: true,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: TextField(
                          controller: controller,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                            border: InputBorder.none,
                            hintText: "Type here...",
                            suffixIcon: IconButton(
                              onPressed: pickImage,
                              icon: Icon(
                                Icons.image,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      processInput();
                      // processOfficial();
                    },
                    child: Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
                    style: ElevatedButton.styleFrom(
                        shape: CircleBorder(),
                        backgroundColor: Colors.blue,
                        padding: EdgeInsets.all(20)),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
