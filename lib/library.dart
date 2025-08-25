import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hive/hive.dart';

class Library extends StatefulWidget {
  const Library({super.key});

  @override
  State<Library> createState() => _LibraryState();
}

class _LibraryState extends State<Library> {
  TextEditingController titlecontroller = TextEditingController();
  TextEditingController authorcontroller = TextEditingController();
  TextEditingController yearcontroller = TextEditingController();
  TextEditingController ratingcontroller = TextEditingController();

  List<Map<String, String>> books = [];

  late Box box;

  int? editingIndex;

  void addBooks() {
    setState(() {
      books.add({
        'title': titlecontroller.text,
        'author': authorcontroller.text,
        'year': yearcontroller.text,
        'rating': ratingcontroller.text
      });
    });

    print(books);

    saveBooks();
    clearControllers();
    Navigator.pop(context);
  }

  void deleteBooks(int index) {
    setState(() {
      books.removeAt(index);
    });
  }

  void editBooks(int index) {
    editingIndex = index;

    titlecontroller.text = books[index]['title'] ?? "";
    authorcontroller.text = books[index]['author'] ?? "";
    yearcontroller.text = books[index]['year'] ?? "";
    ratingcontroller.text = books[index]['rating'] ?? "";

    showBottomSheetBooks();
  }

  void initState() {
    super.initState();
    openBox();
  }

  openBox() async {
    box = await Hive.box('mybox');
    loadBooks();
  }

  void loadBooks() {
    List<Map<String, String>>? libraryBooks = box.get("books")?.cast<String>();
    if (libraryBooks != null) {
      setState(() {
        books = List<Map<String, String>>.from(libraryBooks);
      });
    }
  }

  void saveBooks() {
    setState(() {
      box.put('books', books.map((e) => Map<String, String>.from(e)).toList());
    });
  }

  void clearControllers() {
    titlecontroller.clear();
    authorcontroller.clear();
    yearcontroller.clear();
    ratingcontroller.clear();
  }

  void updateBooks() {
    setState(() {
      books[editingIndex!] = ({
        'title': titlecontroller.text,
        'author': authorcontroller.text,
        'year': yearcontroller.text,
        'rating': ratingcontroller.text
      });

      saveBooks();
      editingIndex = null;
      clearControllers();
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text("LIBRARY"),
          backgroundColor: Colors.blue,
          centerTitle: true),
      body: ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.cyanAccent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            books[index]['title']!,
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            editBooks(index);
                          },
                          icon: Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () {
                            deleteBooks(index);
                          },
                          icon: Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
                    SizedBox(height: 15),
                    Text(books[index]['author']!,
                        style: TextStyle(fontSize: 18)),
                    SizedBox(height: 15),
                    Text(books[index]['year']!,
                        style: TextStyle(fontSize: 18)),
                    SizedBox(height: 15),
                    Text(books[index]['rating']!,
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: () {
            editingIndex = null;
            clearControllers();
            showBottomSheetBooks();
          },
          child: Text("+")),
    );
  }

  showBottomSheetBooks() {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return Container(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                children: [
                  SizedBox(height: 10),
                  TextField(
                      controller: titlecontroller,
                      decoration: InputDecoration(
                          labelText: "Title",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)))),
                  SizedBox(height: 10),
                  TextField(
                      controller: authorcontroller,
                      decoration: InputDecoration(
                          labelText: "Author",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)))),
                  SizedBox(height: 10),
                  TextField(
                      controller: yearcontroller,
                      decoration: InputDecoration(
                          labelText: "Year",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)))),
                  SizedBox(height: 10),
                  TextField(
                      controller: ratingcontroller,
                      decoration: InputDecoration(
                          labelText: "Rating",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)))),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                          onPressed: () {
                            if (editingIndex == null) {
                              addBooks();
                            } else {
                              updateBooks();
                            }
                          },
                          child: Text(editingIndex == null ? "Add" : "Update")),
                      SizedBox(width: 5),
                      ElevatedButton(
                          onPressed: () {
                            editingIndex = null;
                            clearControllers();
                            Navigator.pop(context);
                          },
                          child: Text("cancel")),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
  }
}
