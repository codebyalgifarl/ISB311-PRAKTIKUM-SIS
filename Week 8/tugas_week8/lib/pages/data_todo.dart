import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tugas_week8/pages/item_card.dart';

class DataMhs extends StatefulWidget {
  const DataMhs({super.key});

  @override
  State<DataMhs> createState() => _DataMhs();
}

class _DataMhs extends State<DataMhs> {
  @override
  Widget build(BuildContext context) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference mahasiswa = firestore.collection('todo');

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamed(context, 'home_screen');
          },
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, 'add_todo');
              },
              child: const Icon(
                Icons.add,
                size: 26.0,
              ),
            ),
          ),
        ],
        title: const Text('To-Do-List'),
        backgroundColor: const Color(0xFF6F35A5),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6F35A5),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.pushNamed(context, 'add_todo');
        },
        child: const Icon(Icons.add),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ListView(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    StreamBuilder<QuerySnapshot>(
                      stream: mahasiswa.snapshots(),
                      builder: (_, snapshot) {
                        if (snapshot.hasData) {
                          return Column(
                            children: snapshot.data!.docs
                                .map<Widget>(
                                  (e) => ItemCard(
                                    (e.data() as dynamic)['desc_task'] ?? 'N/A',
                                    (e.data() as dynamic)['date_create'] ??
                                        'N/A',
                                    (e.data() as dynamic)['due_date'] ?? 'N/A',
                                    (e.data() as dynamic)['priority'] ?? 'N/A',
                                    e.id,
                                  ),
                                )
                                .toList(),
                          );
                        } else if (snapshot.hasError) {
                          return Text('Error: ${snapshot.error}');
                        } else {
                          return const Text('Loading');
                        }
                      },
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