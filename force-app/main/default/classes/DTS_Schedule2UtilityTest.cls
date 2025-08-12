@isTest
private class DTS_Schedule2UtilityTest {

    @isTest
    static void testAddSupervisorInformation() {
        // Prepare test input
        Map<String, Object> input = new Map<String, Object>{
            'ApplicationId' => '001xx000003DGXAAA4',
            'SectionOrder' => 5,
            'Supervisors' => new List<Object>{
                new Map<String, Object>{
                    'QualifiedSupervisorBCIN' => '123456',
                    'NameOfQualifiedSupervisor' => 'John Doe'
                },
                new Map<String, Object>{
                    'QualifiedSupervisorBCIN' => '789012',
                    'NameOfQualifiedSupervisor' => 'Jane Smith'
                }
            }
        };
        
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        // Call the utility
        DTS_Schedule2Utility utility = new DTS_Schedule2Utility();
        Map<String, Object> args = new Map<String, Object>{
            'input' => input,
            'output' => output,
            'options' => options
        };

        Object result = utility.call('addSupervisorInformation', args);

        // Assertions
        System.assertEquals(true, result, 'Expected method to return true');
        System.assert(output.containsKey('SupervisorList'), 'Output should contain SupervisorList');

        List<Map<String, String>> supervisorList = (List<Map<String, String>>) output.get('SupervisorList');
        System.assertEquals(4, supervisorList.size(), 'There should be 4 entries (2 supervisors × 2 fields)');

        for (Map<String, String> entry : supervisorList) {
            System.assertEquals('001xx000003DGXAAA4', entry.get('ApplicationId'));
            System.assertEquals('5', entry.get('SectionOrder'));
            System.assertEquals('Text', entry.get('DataType'));
            System.assertEquals('Qualified supervisor information', entry.get('SectionName'));
        }
    }

    @isTest
    static void testInvalidAction() {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        DTS_Schedule2Utility utility = new DTS_Schedule2Utility();
        Map<String, Object> args = new Map<String, Object>{
            'input' => input,
            'output' => output,
            'options' => options
        };

        Object result = utility.call('unknownAction', args);

        System.assertEquals(true, result, 'Should return true even if action is not matched');
        System.assert(output.containsKey('result'), 'Output should contain default result key');
    }
}