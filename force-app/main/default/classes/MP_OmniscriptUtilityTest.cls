/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class MP_OmniscriptUtilityTest {

    @isTest
    static void testValidFileTypeValidation() {
        MP_OmniscriptUtility util = new MP_OmniscriptUtility();

        Map<String, Object> file1 = new Map<String, Object>{
            'filename' => 'document1.pdf'
        };
        Map<String, Object> file2 = new Map<String, Object>{
            'filename' => 'document2.pdf'
        };

        Map<String, Object> fileUploadNode = new Map<String, Object>{
            'Node1' => new List<Object>{ file1, file2 }
        };

        Map<String, Object> input = new Map<String, Object>{
            'FileUploadNode' => fileUploadNode,
            'FileNodes' => 'Node1',
            'TypesAllowed' => 'pdf'
        };

        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> args = new Map<String, Object>{
            'input' => input,
            'output' => output,
            'options' => new Map<String, Object>()
        };

        util.call('fileTypeValidation', args);

        System.assertEquals(false, output.get('Node1Error'), 'All files are valid PDFs, should return false error.');
    }

    @isTest
    static void testInvalidFileTypeValidation() {
        MP_OmniscriptUtility util = new MP_OmniscriptUtility();

        Map<String, Object> file1 = new Map<String, Object>{
            'filename' => 'image1.jpg'
        };
        Map<String, Object> file2 = new Map<String, Object>{
            'filename' => 'document1.pdf'
        };

        Map<String, Object> fileUploadNode = new Map<String, Object>{
            'Node1' => new List<Object>{ file1, file2 }
        };

        Map<String, Object> input = new Map<String, Object>{
            'FileUploadNode' => fileUploadNode,
            'FileNodes' => 'Node1',
            'TypesAllowed' => 'pdf'
        };

        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> args = new Map<String, Object>{
            'input' => input,
            'output' => output,
            'options' => new Map<String, Object>()
        };

        util.call('fileTypeValidation', args);

        System.assertEquals(true, output.get('Node1Error'), 'File with .jpg should make validation fail.');
    }

    @isTest
    static void testEmptyFileNodes() {
        MP_OmniscriptUtility util = new MP_OmniscriptUtility();

        Map<String, Object> input = new Map<String, Object>{
            'FileUploadNode' => new Map<String, Object>(),
            'FileNodes' => ''
        };

        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> args = new Map<String, Object>{
            'input' => input,
            'output' => output,
            'options' => new Map<String, Object>()
        };

        util.call('fileTypeValidation', args);

        System.assertEquals(true, output.isEmpty(), 'No validation should be done if FileNodes is empty');
    }

    @isTest
    static void testMissingFileUploadNodeKey() {
        MP_OmniscriptUtility util = new MP_OmniscriptUtility();

        Map<String, Object> fileUploadNode = new Map<String, Object>{
            'OtherNode' => new List<Object>()
        };

        Map<String, Object> input = new Map<String, Object>{
            'FileUploadNode' => fileUploadNode,
            'FileNodes' => 'Node1',
            'TypesAllowed' => 'pdf'
        };

        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> args = new Map<String, Object>{
            'input' => input,
            'output' => output,
            'options' => new Map<String, Object>()
        };

        util.call('fileTypeValidation', args);

        System.assertEquals(false, output.get('Node1Error'), 'Should set Node1Error to false if node not present');
    }

    @isTest
    static void testUnsupportedMethod() {
        MP_OmniscriptUtility util = new MP_OmniscriptUtility();

        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> args = new Map<String, Object>{
            'input' => input,
            'output' => output,
            'options' => new Map<String, Object>()
        };

        util.call('unknownAction', args);

        System.assertEquals('', output.get('result'), 'Should set default result for unsupported action.');
    }
}