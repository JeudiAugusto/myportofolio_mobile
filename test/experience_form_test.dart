import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';

Future<void> submit(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Simpan'));
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Experience: wajib, spasi dan batas 255 karakter', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '   ');
    await submit(tester);
    expect(find.text('Nama Experience tidak boleh kosong!'), findsOneWidget);
    expect(
      find.text('Deskripsi Experience tidak boleh kosong!'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    await tester.enterText(fields.at(0), 'a' * 256);
    await tester.enterText(fields.at(1), 'Deskripsi');
    await tester.enterText(fields.at(2), 'a' * 256);
    await submit(tester);
    expect(find.text('Nama Experience maksimal 255 karakter!'), findsOneWidget);
    expect(find.text('Path Thumbnail maksimal 255 karakter!'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  for (final status in [201, 401, 403]) {
    testWidgets('Experience POST dan respons HTTP $status', (tester) async {
      var writes = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/experiences/');
          if (request.method == 'GET') {
            expect(request.headers['Authorization'], isNull);
            return http.Response(
              '[{"title":"Asisten Riset","description":"Analisis data"}]',
              200,
            );
          }
          writes++;
          expect(request.headers['Authorization'], 'Token contoh');
          final payload = jsonDecode(request.body) as Map;
          expect(payload['title'], 'Asisten Riset');
          expect(payload.containsKey('id'), isFalse);
          return http.Response(status == 201 ? request.body : '{}', status);
        }),
      );
      final auth = AuthState(api, initialToken: 'contoh');
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider.value(value: api),
            ChangeNotifierProvider.value(value: auth),
          ],
          child: const MaterialApp(home: ExperienceFormPage()),
        ),
      );
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), ' Asisten Riset ');
      await tester.enterText(fields.at(1), 'Analisis data');
      await submit(tester);
      expect(writes, 1);
      expect(auth.isLoggedIn, status != 401);
      if (status == 201) {
        await tester.tap(find.text('Asisten Riset'));
        await tester.pumpAndSettle();
        expect(find.text('ID'), findsOneWidget);
        expect(find.text('Analisis data'), findsOneWidget);
      } else if (status == 401) {
        expect(find.text('Username'), findsOneWidget);
      } else {
        expect(find.textContaining('403'), findsOneWidget);
      }
    });
  }

  testWidgets('Experience: layar sempit, teks besar dan keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
    await tester.enterText(find.byType(TextFormField).at(0), 'Pengalaman');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Deskripsi panjang ' * 30,
    );
    await tester.ensureVisible(find.text('Simpan'));
    expect(tester.takeException(), isNull);
  });
}
