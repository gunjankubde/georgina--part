/**
* @File Name : DTS_DocumentDataControllerTest.cls
* @Description :
* @Author : Chitti Priya
* @Last Modified By : Chitti Priya
* @Last Modified On : July 10, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | July 10, 2025 | Chitti Priya  | Initial Version
**/

@isTest
private class DTS_DocumentDataControllerTest {

    @isTest
    static void testCategoryPicklist_withMockedStatic() {
        // Mock DocumentCategory
        DocumentCategory mockCat = (DocumentCategory)
            JSON.deserialize('{"MasterLabel":"Planning Documents"}', DocumentCategory.class);

        DTS_DocumentDataController.mockCategoryList = new List<DocumentCategory>{ mockCat };

        DTS_DocumentDataController controller = new DTS_DocumentDataController();
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        Test.startTest();
        Boolean result = controller.invokeMethod('PopulateDocumentCategoryPicklistValues', input, output, options);
        Test.stopTest();

        System.assert(result);
        System.assert(output.containsKey('options'), 'Should contain options');
        System.assertEquals(1, ((List<Object>)output.get('options')).size(), 'Should return 1 category');
    }

    @isTest
    static void testTypePicklist_withMockedStatic() {
        DocumentCategory mockCat = (DocumentCategory)
            JSON.deserialize('{"MasterLabel":"Planning Documents"}', DocumentCategory.class);
        DocumentType mockType = (DocumentType)
            JSON.deserialize('{"MasterLabel":"Site Plan"}', DocumentType.class);

        DocumentCategoryDocumentType mockRel = (DocumentCategoryDocumentType)
            JSON.deserialize('{}', DocumentCategoryDocumentType.class);
        mockRel.DocumentCategory = mockCat;
        mockRel.DocumentType = mockType;

        DTS_DocumentDataController.mockTypeList = new List<DocumentCategoryDocumentType>{ mockRel };

        DTS_DocumentDataController controller = new DTS_DocumentDataController();
        Map<String, Object> input = new Map<String, Object>{ 'documentCategory' => 'Planning Documents' };
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        Test.startTest();
        Boolean result = controller.invokeMethod('PopulateDocumentTypePicklistValues', input, output, options);
        Test.stopTest();

        System.assert(result);
        System.assert(output.containsKey(''), 'Output map should contain key ""');
        System.assertEquals(1, ((List<Object>)output.get('')).size(), 'Should return 1 document type');
        System.assertEquals('Site Plan', ((Map<String, String>)((List<Object>)output.get(''))[0]).get('documentType'));
    }
}