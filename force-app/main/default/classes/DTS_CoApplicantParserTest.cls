@isTest
public class DTS_CoApplicantParserTest {

    @isTest
    static void testParseWithMultipleCoApplicants() {
        String jsonInput = '{"ApplicationId": "APP123", "CoApplicants": [' +
            '{"CoApplicantPhone": "1234567890", "CoApplicantLastName": "Doe", "CoApplicantEmail": "john@example.com", "CoApplicantFirstName": "John", "CoApplicantType": "Primary"},' +
            '{"CoApplicantPhone": "9876543210", "CoApplicantLastName": "Smith", "CoApplicantEmail": "jane@example.com", "CoApplicantFirstName": "Jane", "CoApplicantType": "Secondary"}]}';

        DTS_CoApplicantParser.DesrializedCoApplicantData result = DTS_CoApplicantParser.parse(jsonInput);

        System.assertEquals('APP123', result.ApplicationId);
        System.assertEquals(2, result.CoApplicantList.size());
        System.assertEquals('Doe', result.CoApplicantList[0].CoApplicantLastName);
        System.assertEquals('Smith', result.CoApplicantList[1].CoApplicantLastName);
    }

    @isTest
    static void testParseWithSingleCoApplicant() {
        String jsonInput = '{"ApplicationId": "APP456", "CoApplicants": ' +
            '{"CoApplicantPhone": "5551234567", "CoApplicantLastName": "Brown", "CoApplicantEmail": "bob@example.com", "CoApplicantFirstName": "Bob", "CoApplicantType": "Primary"}}';

        DTS_CoApplicantParser.DesrializedCoApplicantData result = DTS_CoApplicantParser.parse(jsonInput);

        System.assertEquals('APP456', result.ApplicationId);
        System.assertEquals(1, result.CoApplicantList.size());
        System.assertEquals('Brown', result.CoApplicantList[0].CoApplicantLastName);
    }

    @isTest
    static void testParseWithEmptyCoApplicants() {
        String jsonInput = '{"ApplicationId": "APP789", "CoApplicants": []}';

        DTS_CoApplicantParser.DesrializedCoApplicantData result = DTS_CoApplicantParser.parse(jsonInput);

        System.assertEquals('APP789', result.ApplicationId);
        System.assertEquals(0, result.CoApplicantList.size());
    }
}