/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Thu Jul 17 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Thu Jul 17 2025           Deep Desai                   Initial Version
 ***/

@isTest
private class DTS_ParcelOwnerServiceTest {

    class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            String endpoint = req.getEndpoint();

            if (endpoint.contains('GeometryServer/buffer')) {
                res.setBody('{"geometries": [{"rings": [[[0, 0], [1, 0], [1, 1], [0, 1], [0, 0]]]}]}');
            } else if (endpoint.contains('AssessmentParcels')) {
                res.setBody('{"objectIdFieldName":"OBJECTID","globalIdFieldName":"","geometryType":"esriGeometryPolygon","spatialReference":{"wkid":102100,"latestWkid":3857},"fields":[{"name":"OBJECTID","alias":"OBJECTID","type":"esriFieldTypeOID"},{"name":"arn","alias":"arn","type":"esriFieldTypeString","length":254},{"name":"Roll_Num_Short","alias":"Roll_Num_Short","type":"esriFieldTypeString","length":25},{"name":"create_date","alias":"create_date","type":"esriFieldTypeDate","length":8},{"name":"MOD_DATE","alias":"MOD_DATE","type":"esriFieldTypeDate","length":8},{"name":"Legal_Description","alias":"Legal_Description","type":"esriFieldTypeString","length":254},{"name":"Mun_Address","alias":"Mun_Address","type":"esriFieldTypeString","length":200}],"features":[{"attributes":{"OBJECTID":20968,"arn":"197000013989000","Roll_Num_Short":null,"create_date":1741351344000,"MOD_DATE":1741381543000,"Legal_Description":"CON 9 PT LOT 14","Mun_Address":null},"geometry":{"rings":[[[-8838516.1007012427,5511669.0748614911],[-8838547.7585201208,5511836.2826644555],[-8838586.9586973805,5512042.3917344548],[-8838610.3905810509,5512170.0749704121],[-8838048.5536290314,5512301.8322391054],[-8838029.2191645838,5512193.5345351845],[-8837940.1371483169,5511702.7961884113],[-8837904.5785963461,5511506.7949775131],[-8837906.0111912675,5511506.3857169496],[-8838066.5151519924,5511458.8756735642],[-8838227.0246476438,5511411.3614688581],[-8838391.9326636437,5511362.5423460314],[-8838417.095298063,5511492.3830537172],[-8838478.2617454249,5511474.2740566237],[-8838516.1007012427,5511669.0748614911]]]}}]}');
            } else if (endpoint.contains('dts_OwnersMails')) {
                res.setBody(
                    '{"geometryType": "esriGeometryPolygon", "features": [' +
                    '{"attributes": {' +
                        '"Client_Name":"TENGNAGEL, DOLF AND TENGNAGEL, DONNA",' +
                        '"Mailing_Address_1":"25189 MCCOWAN RD ",' +
                        '"Mailing_Address_3":"SUTTON, ON L0E1R0",' +
                        '"arn":"197000011905500",' +
                        '"Client_code":"TENGD001",' +
                        '"OBJECTID":"5147"' +
                    '}},' +
                    '{"attributes": {' +
                        '"Client_Name":"MOLINARO, DOMENIC AND TINKER, DONNA",' +
                        '"Mailing_Address_1":"25198 MCCOWAN ROAD ",' +
                        '"Mailing_Address_3":"SUTTON, ON L0E1R0",' +
                        '"arn":"197000011906000",' +
                        '"Client_code":"MOLID001",' +
                        '"OBJECTID":"5141"' +
                    '}},' +
                    '{"attributes": {' +
                        '"Client_Name":"EDGE CASE",' +
                        '"Mailing_Address_1":"456 Unknown Blvd",' +
                        '"Mailing_Address_3":"NoValidFormat",' + // malformed
                        '"arn":"999000000000000",' +
                        '"Client_code":"EDGE001",' +
                        '"OBJECTID":"9999"' +
                    '}}' +
                    ']}'
                );
            } else {
                res.setBody('{"message": "Mock default response"}');
            }

            return res;
        }
    }

    @isTest
    static void testGetParcelOwners_CreatesOwnersFromMockedData() {
        // Create mock required records
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Asset ast = new Asset(Name = 'Test Asset', AccountId = acc.Id, DTS_Roll_Number__c = 'ARN123');
        insert ast;

        RegulatoryAuthorizationType rat = new RegulatoryAuthorizationType(Name = 'RAT 1', DTS_File_Number_Format__c = 'LIC-{YYYY}-{0000}');
        insert rat;

        BusinessLicenseApplication app = new BusinessLicenseApplication(Category = 'Permit', LicenseTypeId = rat.Id, DTS_FileNumber__c = 'LIC-2023-0001', AppliedDate = System.now());
        insert app;

        AuthApplicationAsset link = new AuthApplicationAsset(RgltyAuthApplicationId = app.Id, AssetId = ast.Id);
        insert link;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        List<DTS_ParcelOwnerService.DTS_ParcelOwner> result = DTS_ParcelOwnerService.getParcelOwners(app.Id, '100');
        Test.stopTest();

        System.assertEquals(3, result.size(), 'Should return two owners');

        DTS_ParcelOwnerService.DTS_ParcelOwner owner1 = result[0];
        System.assertEquals('TENGNAGEL, DOLF AND TENGNAGEL, DONNA', owner1.ownerName);
        System.assertEquals('25189 MCCOWAN RD ', owner1.mailingStreet);
        System.assertEquals('SUTTON', owner1.mailingCity);
        System.assertEquals('ON', owner1.mailingState);
        System.assertEquals('L0E1R0', owner1.mailingPostalCode);
        System.assertEquals('197000011905500', owner1.arn);
        System.assertEquals('TENGD001', owner1.clientCode);
        System.assertEquals('5147', owner1.objectId);

        DTS_ParcelOwnerService.DTS_ParcelOwner owner2 = result[1];
        System.assertEquals('MOLINARO, DOMENIC AND TINKER, DONNA', owner2.ownerName);
        System.assertEquals('25198 MCCOWAN ROAD ', owner2.mailingStreet);
        System.assertEquals('SUTTON', owner2.mailingCity);
        System.assertEquals('ON', owner2.mailingState);
        System.assertEquals('L0E1R0', owner2.mailingPostalCode);
        System.assertEquals('197000011906000', owner2.arn);
        System.assertEquals('MOLID001', owner2.clientCode);
        System.assertEquals('5141', owner2.objectId);

    }
}