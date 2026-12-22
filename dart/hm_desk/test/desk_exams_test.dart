// r21 personalisation: Desk exam pickers list every catalogue track, not only TNPSC.
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_desk/hm_desk.dart';

void main() {
  tearDown(() => setDeskExams({}));

  test('falls back to the TNPSC list only until the catalogue loads', () {
    setDeskExams({});
    expect(deskExams.keys, contains('tnpsc-group-4'));
  });

  test('uses the catalogue once loaded, so SSC CGL can be picked', () {
    setDeskExams({'ssc-cgl': 'SSC CGL', 'tnpsc-group-4': 'TNPSC Group 4'});
    expect(deskExams['ssc-cgl'], 'SSC CGL');
    expect(deskExams.length, 2);
  });
}
