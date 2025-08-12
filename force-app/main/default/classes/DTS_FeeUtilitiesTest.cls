/**
* @File Name : DTS_FeeUtilitiesTest.cls
* @Description : Call Decision Table from OS
* @Author :  MuniPaaS Corporation
* @Last Modified By : Chitti Priya
* @Last Modified On : July 21, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 21, 2025 |  Chitti Priya | Initial Version
**/
@isTest
public class DTS_FeeUtilitiesTest {

    @isTest
    static void testCallDTSGetPermitFee() {
        Map<String, Object> inputMap = new Map<String, Object>{
            'ApplicationType' => 'Site Alteration and Entrance Permit'
        };
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> args = new Map<String, Object>{
            'input' => inputMap,
            'output' => outputMap,
            'options' => new Map<String, Object>()
        };

        Test.startTest();
        DTS_FeeUtilities feeUtil = new DTS_FeeUtilities();
        Object result = feeUtil.call('callDTSGetPermitFee', args);
        Test.stopTest();

        System.assertEquals(true, result, 'callDTSGetPermitFee should return true');
    }

    @isTest
    static void testCallDTSCalculateFee() {
        Map<String, Object> inputs = new Map<String, Object>();
        Map<String, Object> outputs = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        // Prepare FeeDependent with ranges and without
        List<Map<String, Object>> feeList = new List<Map<String, Object>>{
            new Map<String, Object>{
                'UnitOfMeasure' => 'Each',
                'Fee' => 200
            },
            new Map<String, Object>{
                'UnitOfMeasure' => 'Per Dwelling Unit',
                'Fee' => 100,
                'Range' => '1-5'
            },
            new Map<String, Object>{
                'UnitOfMeasure' => 'Per Dwelling Unit',
                'Fee' => 150,
                'Range' => '6+'
            },
            new Map<String, Object>{
                'UnitOfMeasure' => 'Per Dwelling Unit',
                'Fee' => 150
            }
        };

        Map<String, Object> service1 = new Map<String, Object>{
            'ServiceProvided' => 'Planning Fee',
            'Fee' => feeList,
            'GL' => '12345'
        };

        List<Map<String, Object>> calculateFee = new List<Map<String, Object>>{ service1 };

        inputs.put('CalculateFee', calculateFee);
        inputs.put('Measurement', new Map<String, Object>{ 'DwellingUnit' => 7 });
 		
		 Map<String, Object> args = new Map<String, Object>{
            'input' => inputs,
            'output' => outputs,
            'options' => options
        };

		Test.startTest();
        DTS_FeeUtilities feeUtil = new DTS_FeeUtilities();
        Object result = feeUtil.call('callDTSCalculateFee', args);
        Test.stopTest();

        System.assertEquals(true, result, 'callDTSCalculateFee should return true');
        System.assert(outputs.containsKey('calculateFee'), 'Output should contain calculateFee');
        List<Map<String, Object>> resultList = (List<Map<String, Object>>) outputs.get('calculateFee');
        System.assert(resultList[0].containsKey('CalculatedFee'), 'Should calculate fee');
        System.debug('Calculated Fee: ' + resultList[0].get('CalculatedFee'));
    }

    @isTest
    static void testCallableInterface() {
        DTS_FeeUtilities feeUtil = new DTS_FeeUtilities();
        Map<String, Object> inputMap = new Map<String, Object>{
            'ApplicationType' => 'TestApp'
        };
        Map<String, Object> outputMap = new Map<String, Object>();
        Map<String, Object> args = new Map<String, Object>{
            'input' => inputMap,
            'output' => outputMap,
            'options' => new Map<String, Object>()
        };

        Test.startTest();
        Object result = feeUtil.call('UnknownMethod', args);
        Test.stopTest();

        System.assertEquals(true, result, 'Unknown methods should return true by default');
    }
}