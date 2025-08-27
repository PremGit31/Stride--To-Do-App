import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:Stride/login_screen.dart';
import 'package:uuid/uuid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  
  final TextEditingController editTodoController = TextEditingController(); // Controller for editing todo items
  final TextEditingController addTodoController = TextEditingController(); // Controller for the text field
  FirebaseFirestore db = FirebaseFirestore.instance; // Initialize Firestore instance
  List<dynamic> tasks = []; // List to hold todo items
  
  addtodo(String newTask) async {
    var uuid = Uuid();
    String id = uuid.v8(); // Generate a unique ID for the task 
    tasks.add(newTask); // Add the new task to the list
    await db
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser?.uid)
      .collection('todos')
      .doc(id)
      .set({'tasks':newTask,"id":id});
    addTodoController.clear();
    Navigator.pop(context);
    // getTodo(); // Refresh the todo list after adding a new task
  }

  // getTodo() async{
  //   try{
  //     tasks.clear(); // Clear the existing tasks list
  //     QuerySnapshot<Map<String, dynamic>> task = await db
  //       .collection('users')
  //       .doc(FirebaseAuth.instance.currentUser?.uid)
  //       .collection('todos')
  //       .get();
  //     print(task.docs.length);
  //     for(var element in task.docs){
  //       Map<String,dynamic> taskName = element.data();
  //       tasks.add(taskName); // Add each task to the tasks list
  //     } // Fetch the todo items from Firestore
  //     setState(() {});
  //   } catch (e) {
  //     print('Tasks empty: $e'); // Handle any errors that occur during fetching
  //   }
  // }

  editTask(String editedTask, String id) async {
    QuerySnapshot<Map<String, dynamic>> doc = await db
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser?.uid)
      .collection('todos')
      .where('id', isEqualTo: id)
      .get();

    if (doc.docs.isNotEmpty) {
      String docId = doc.docs[0].id;
      await db
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser?.uid)
        .collection('todos')
        .doc(docId)
        .set({'tasks': editedTask, 'id': id});
    }

    editTodoController.clear();
    Navigator.pop(context); // Close the dialog after editing
    print(tasks);
    // getTodo(); // Refresh the todo list after editing
  }

  deleteTask(String id) async {
    QuerySnapshot<Map<String, dynamic>> doc = await db
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser?.uid)
      .collection('todos')
      .where('id', isEqualTo: id) 
      .get();

    String docId = doc.docs[0].id;
    await db
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser?.uid)
      .collection('todos')
      .doc(docId).delete(); // Delete the task from Firestore
    // getTodo(); // Refresh the todo list after deletion
  }

  logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),(val) => false);
  }
  
  @override
  void initState() {
   ////// TODO: implement initState
    super.initState();
    // getTodo(); // Fetch the todo list when the screen is initialized
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 251, 219, 177),
        leading: IconButton(
          onPressed: () {
            Navigator.pushNamed(context, '/profile'); // Navigate to the profile screen
          },
          icon: const Icon(Icons.person, color: Colors.black),
        ),
        centerTitle: true,
        title: const Text('My To-dos', style: TextStyle(
          color: Colors.black,
          fontSize: 20.0,
          fontWeight: FontWeight.bold,
        ),),
        actions: [
          IconButton(onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Logout', style: TextStyle(fontSize: 18.0)),
                content: Text('Do you want to logout?\nYour tasks will be saved.'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text('No', style: TextStyle(color: Colors.red)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      logout(); // Call the logout method
                    },
                    child: Text('Yes'),
                  ),
                ],
              )
            );
          },
          icon: const Icon(Icons.logout, color: Colors.black)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(context: context, builder: (context) => AlertDialog(
            title: Text('What do you want to do?',
              style: TextStyle(
                fontSize: 18.0,
              ),
            ),
            content: TextField(
              controller: addTodoController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Task name',
                  hintStyle: TextStyle(
                    fontSize: 16.0,
                    color: Colors.grey[600],
                  ),
                  border: OutlineInputBorder(),
                ), 
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Cancel', style: TextStyle(color: Colors.red)),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Add task logic here
                    addtodo(addTodoController.text);
                  },
                  child: Text('Add'),
                ),
              ],
          ));
        },
        child: Icon(Icons.add, color: Colors.black, size: 22.0),
      ),
      body: 
      
      Padding(
        padding: const EdgeInsets.all(12.0),
        child: StreamBuilder(
          stream: db.collection('users')
        .doc(FirebaseAuth.instance.currentUser?.uid)
        .collection('todos')
        .snapshots(),
          builder: (context, asyncSnapshot) {
            if(asyncSnapshot.connectionState == ConnectionState.active || 
            asyncSnapshot.connectionState == ConnectionState.done) {
              if(asyncSnapshot.data?.docs.isEmpty ?? false) {
                return Center(
                  child: Text(
                    'No tasks available. Add a task to get started!',
                    style: TextStyle(fontSize: 18.0, color: Colors.grey[600]),
                  ),
                );
              }
              return ListView.separated(
              separatorBuilder: (context, index) => SizedBox
                (height: 10.0), // Space between list items
              itemCount: asyncSnapshot.data!.docs.length,
              itemBuilder: (context, index) {
                Map<String, dynamic>? task = asyncSnapshot.data?.docs[index].data();
                return ListTile(
                tileColor: const Color.fromARGB(255, 243, 241, 241),
                leading: Text(
                  '${index+1}',
                  style: TextStyle(
                    fontSize: 18.0,
                    color: Colors.grey[600],
                  ),
                ),
                title: Text(task?['tasks']),
                trailing: Row (
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  IconButton(onPressed: () {
                    editTodoController.text = (task?['tasks']); // Set the text field to the current task
                    showDialog(context: context, builder: (context)
                    => AlertDialog(
                      title: Text('Edit Task', style: TextStyle(fontSize: 18.0)),
                      content: TextField(
                        autofocus: true,
                        controller: editTodoController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          
                          hintStyle: TextStyle(
                            fontSize: 16.0,
                            color: Colors.grey[600],
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),                    
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('Cancel', style: TextStyle(color: Colors.red)),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            editTask(editTodoController.text, task?['id']); // Call the method to edit the task
                          },
                          child: Text('Save'),
                        ),
                      ],
                    )
                  );
                  }, icon: const Icon(Icons.edit, color: Colors.black)),
                  IconButton(onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                      title: Text('Delete Task', style: TextStyle(fontSize: 18.0)),
                        content: Text('Do you want to delete this task?'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('No', style: TextStyle(color: Colors.red)),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              deleteTask(task?['id']); // Call the method to delete the task
                            },
                            child: Text('Yes'),
                          ),
                        ],
                      ) 
                    ); // Call deleteTodo method to remove the task
                  }, icon: const Icon(Icons.delete, color: Colors.black)),
                ],),
              );
              },
            );
          }
          return Center(
            child: CircularProgressIndicator.adaptive(),
          );
          }
        ),
      )
    );
  }
}