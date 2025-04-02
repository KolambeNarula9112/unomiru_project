import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/models/sync_model.dart';
import 'package:unomiru/services/auto_sync_services.dart';
import 'package:unomiru/services/sync_preferences.dart';
import 'package:unomiru/views/screen/sync_scanner_screen.dart';

class SyncListScreen extends StatefulWidget {
  const SyncListScreen({super.key});

  @override
  State<SyncListScreen> createState() => _SyncListScreenState();
}

class _SyncListScreenState extends State<SyncListScreen> {
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: CustomColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: CustomColors.background,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // const Icon(Icons.menu_outlined, color: CustomColors.blackColor),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: const Icon(
                  Icons.arrow_back,
                ),
              ),
              const SizedBox(width: 10),
              Image.asset(
                'assets/app_logo.png',
                height: 70,
                width: 40,
              ),
              const SizedBox(
                width: 10,
              ),
              const Text("Pending for sync"),
            ],
          ),
          actions: [
            Column(
              children: [
                IconButton(
                  onPressed: () {
                    AutoSyncServices.autoSync(context).then((_) {
                      setState(() {});
                    });
                  },
                  icon: const Icon(Icons.sync),
                ),
              ],
            ),
            const SizedBox(width: 10),
          ],
        ),
        body: FutureBuilder<List<SyncModel>>(
            future: SyncPreferences.getSyncList(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    "Error: ${snapshot.error}",
                  ),
                );
              }
              final draftList = snapshot.data;
              return (draftList == null || draftList.isEmpty)
                  ? const Center(child: Text("No cards pending for sync"))
                  : ListView.builder(
                      itemCount: draftList.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SyncScannerScreen(
                                  offilineModel: draftList[index],
                                  index: index,
                                ),
                              ),
                            ).then((_) => setState(() {}));
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              width: 200,
                              height: 100,
                              decoration: BoxDecoration(
                                color: CustomColors.appBeigeColor.withOpacity(0.3),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(
                                    10,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                                    child: Image.memory(
                                      height: 70,
                                      width: 70,
                                      fit: BoxFit.cover,
                                      base64Decode(
                                        draftList[index].visitngCardBase64,
                                      ),
                                    ),
                                  ),
                                  ClipRRect(
                                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                                    child: Image.memory(
                                      height: 70,
                                      width: 70,
                                      fit: BoxFit.cover,
                                      base64Decode(
                                        draftList[index].selfiePicBase64,
                                      ),
                                    ),
                                  ),
                                  ClipRRect(
                                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                                    child: Image.memory(
                                      height: 70,
                                      width: 70,
                                      fit: BoxFit.cover,
                                      base64Decode(
                                        draftList[index].properPicBase64,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
            }));
  }
}
