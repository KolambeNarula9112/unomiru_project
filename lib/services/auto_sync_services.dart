// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:unomiru/config/helper.dart';
import 'package:unomiru/models/ocr_response_model.dart';
import 'package:unomiru/services/opportunity_api_services.dart';
import 'package:unomiru/services/sync_preferences.dart';

class AutoSyncServices {
  static bool isSyncing = false;

  static Future<void> autoSync(BuildContext context) async {
    if (isSyncing) {
      Helper.snacker(context, "Sync already in progress.");
      return;
    }
    isSyncing = true;
    try {
      final syncList = await SyncPreferences.getSyncList();
      if (syncList.isEmpty) {
        Helper.snacker(context, "No data to sync");
        return;
      }
      Helper.snacker(context, "Sync started.");
      int noOfSuccessed = 0;
      int noOfFailed = 0;

      for (int i = 0; i < syncList.length; i++) {
        try {
          final element = syncList[i];
          final oCRData = await _ocrOpportunity(cardImageBase64: element.visitngCardBase64);
          await _submitOpportunity(
            index: (syncList.length - 1) - i,
            oCRData: oCRData,
            cardImage: element.visitngCardBase64,
            selfieImage: element.selfiePicBase64,
            propertyImage: element.properPicBase64,
            clickeAt: element.clickedAt,
          );
          noOfSuccessed++;
        } on SocketException catch (_) {
          Helper.snacker(context, "No internet connection. Please try again later.");
          break;
        } catch (e) {
          noOfFailed++;
        }
      }
      Helper.snacker(context, "Sync completed. $noOfSuccessed successed, $noOfFailed failed.");
    } catch (e) {
      debugPrint('DEBUG: $e');
    } finally {
      isSyncing = false;
    }
  }

  static Future<OCRResponseModel> _ocrOpportunity({required String cardImageBase64}) async {
    final request = await OpportunityAPIService.ocrOpportunity(cardImageBase64: cardImageBase64);
    final response = await request.send();
    if (response.statusCode == 200) {
      final responseData = await response.stream.bytesToString();
      final data = jsonDecode(responseData);
      return OCRResponseModel.fromJson(data);
    } else {
      throw 'Failed to upload image: ${response.statusCode}.';
    }
  }

  static Future<void> _submitOpportunity({
    required int index,
    required OCRResponseModel oCRData,
    required String cardImage,
    required String selfieImage,
    required String propertyImage,
    required DateTime clickeAt,
  }) async {
    final request = await OpportunityAPIService.submitOpportunity(
      pname: oCRData.name ?? '',
      pemail: oCRData.email ?? '',
      address: oCRData.address ?? '',
      latitude: '40.712776',
      longitude: '-74.005974',
      designation: oCRData.designation ?? '',
      companyName: oCRData.company ?? '',
      mobileNumber: oCRData.phone ?? '',
      visitingImageBase64: cardImage,
      selfieImageBase64: selfieImage,
      propertyImageBase64: propertyImage,
      clickeAt: clickeAt,
    );

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      debugPrint('DEBUG: Synced $index');
      await SyncPreferences.deleteSingleSync(index: index);
    } else {
      throw 'Failed to update opportunity: ${response.statusCode}';
    }
  }
}
