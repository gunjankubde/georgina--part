/**
* @File Name : DTS_FeeUtilities.cls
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

public class DTS_FeeUtilities implements Callable {

	// Entry point for OmniStudio to call different actions dynamically
	public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        return invokeMethod(action, input, output, options);
    }

    // Dispatches the method call based on the given action name
    private static Boolean invokeMethod(String methodName, Map<String,Object> input, 
      Map<String,Object> output, Map<String,Object> options) {  
        if('callDTSGetPermitFee'.equalsIgnoreCase(methodName)) {
            return callDTSGetPermitFee(input,output,options);
        } else  if('callDTSCalculateFee'.equalsIgnoreCase(methodName)) {
            return callDTSCalculateFee(input,output,options);
        }     
        return true;    
    }  

	// Converts a fee string like "1-5:100;6+:200" into list of fee maps
	private static List<Map<String, Object>> buildFeeDependentList(Map<String, Object> row) {
		List<Map<String, Object>> feeDependentList = new List<Map<String, Object>>();

		String unit = (String) row.get('UnitOfMeasure');
		String feeStr = (String) row.get('Fee');

		// If the fee string contains semicolons, it indicates multiple fee ranges
		if (feeStr != null && feeStr.contains(';')) {
			List<String> parts = feeStr.split(';'); // Split the fee string into parts like "1-5:100", "6+:200"

			for (String part : parts) {
				if (part.contains(':')) {
					List<String> subParts = part.split(':'); // Separate range and fee value

					if (subParts.size() == 2) {
						String range = subParts[0];  // e.g., "1-5" or "6+"
						String fee = subParts[1];    // e.g., "100" or "200"

						// Build fee map for each range
						Map<String, Object> feeEntry = new Map<String, Object>();
						feeEntry.put('UnitOfMeasure', unit);
						feeEntry.put('Range', range);
						feeEntry.put('Fee', fee);
						feeDependentList.add(feeEntry); // Add to the final list
					}
				}
			}
		} else {
			// Single flat fee with no range (or one global range)
			Map<String, Object> feeEntry = new Map<String, Object>();
			feeEntry.put('UnitOfMeasure', unit);
			feeEntry.put('Fee', feeStr);

			// If original row has a predefined range, include it
			if (row.containsKey('Range')) {
				feeEntry.put('Range', row.get('Range'));
			}

			feeDependentList.add(feeEntry);
		}

		return feeDependentList;
	}

	// Calls the Decision Table 'DTSGetFee' and returns parsed fee structure grouped by ServiceProvided
	public static boolean callDTSGetPermitFee(Map<String,Object> inputs, 
      Map<String,Object> outputs, Map<String,Object> options) {
		try {
			String applicationType = (String) inputs.get('ApplicationType');

			Map<String, List<Map<String, Object>>> groupedByServiceProvided = new Map<String, List<Map<String, Object>>>();

			Datetime dt = DateTime.now();
			String formatted = dt.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'');

			Id decisionTableRecordId = [SELECT id FROM DecisionTable WHERE DeveloperName = 'DTSGetFee'].Id;

			// Construct DecisionTableInput conditions
			ConnectApi.DecisionTableInput input = new ConnectApi.DecisionTableInput();
			input.conditions = new List<ConnectApi.DecisionTableCondition>();

			ConnectApi.DecisionTableCondition conditionApplicationType = new ConnectApi.DecisionTableCondition();
			conditionApplicationType.fieldName = 'ApplicationType';
			conditionApplicationType.value = applicationType;
			input.conditions.add(conditionApplicationType);

			// You may set FromDate and ToDate values if required by decision table logic
			ConnectApi.DecisionTableCondition conditionFromDate = new ConnectApi.DecisionTableCondition();
			conditionFromDate.fieldName = 'FromDate';
			input.conditions.add(conditionFromDate);

			ConnectApi.DecisionTableCondition conditionToDate = new ConnectApi.DecisionTableCondition();
			conditionToDate.fieldName = 'ToDate';
			input.conditions.add(conditionToDate);

			// Execute decision table
			ConnectApi.DecisionTableOutcome output = ConnectApi.DecisionTable.execute(decisionTableRecordId, input);

			for (ConnectApi.DecisionTableOutcomeItem parsed : output.outcomeList) {
				String key = (String)parsed.values.get('ServiceProvided');
				Map<String, Object> row = new Map<String, Object>(parsed.values);

				// Parse fees and ranges
				List<Map<String, Object>> feeDependentList = buildFeeDependentList(row);

				// Remove raw fields to avoid duplication
				row.remove('UnitOfMeasure');
				row.remove('Fee');

				// Group by ServiceProvided
				if (!groupedByServiceProvided.containsKey(key)) {
					row.put('FeeDependent', feeDependentList);
					groupedByServiceProvided.put(key, new List<Map<String, Object>>{ row });
				} else {
					List<Map<String, Object>> existingList = groupedByServiceProvided.get(key);
					Map<String, Object> existingRow = existingList[0];

					if (existingRow.containsKey('FeeDependent')) {
						List<Map<String, Object>> existingFees = (List<Map<String, Object>>)existingRow.get('FeeDependent');
						existingFees.addAll(feeDependentList);
					} else {
						existingRow.put('FeeDependent', feeDependentList);
					}
				}
			}

			// Flatten and send result, coming as list of list, only need list
			List<Map<String, Object>> flatList = new List<Map<String, Object>>();
			for (List<Map<String, Object>> sublist : groupedByServiceProvided.values()) {
				flatList.addAll(sublist);
			}
			outputs.put('PermitResult', flatList);

		} catch(Exception ex) {
			System.debug('Exception: ' + ex);
		}

		return true;
	}

	// Calculates fees based on measurements and units
	public static boolean callDTSCalculateFee(Map<String,Object> inputs, 
      Map<String,Object> outputs, Map<String,Object> options) {
		try {
			System.debug('msg');
			List<Map<String, Object>> calculateFee = (List<Map<String, Object>>) inputs.get('CalculateFee');
			Map<String, Object> measurement = (Map<String, Object>) inputs.get('Measurement');

			for (Map<String, Object> serviceItem : calculateFee) {
				String serviceProvided = (String) serviceItem.get('ServiceProvided');
				List<Object> feeList = (List<Object>) serviceItem.get('Fee');

				Integer totalFee = 0;
				String calculateFeeInfo;

				// Iterate over each fee entry
				for (Object feeObj : feeList) {
					Map<String, Object> feeEntry = (Map<String, Object>) feeObj;
					Integer fee = Integer.valueOf(feeEntry.get('Fee'));
					String unit = ((String) feeEntry.get('UnitOfMeasure')).trim();
					String key = null;

					if (unit.equalsIgnoreCase('Each')) {
						// Flat fee
						totalFee += fee;
						calculateFeeInfo = (calculateFeeInfo == null) ? String.valueOf(fee) : calculateFeeInfo + ' + ' + fee;
					} else if (unit.startsWith('Per')) {
						// Fee based on measurement (e.g. Per Unit)
						key = unit.replace('Per ', '').replaceAll('\\s+', '');
						if (measurement.containsKey(key)) {
							// get the measument value which entered by the user
							Integer value = Integer.valueOf(measurement.get(key));
							if (feeEntry.containsKey('Range')) {
								// if range exists, then split into lower and upper bound
								String range = (String) feeEntry.get('Range');
								Integer lower = range.contains('+') ? Integer.valueOf(range.split('\\+')[0]) : Integer.valueOf(range.split('-')[0]);
								Integer upper = range.contains('+') ? null : Integer.valueOf(range.split('-')[1]);

								// if upper not null and entered value is >= lower i.e. 
								// 1. enter value = 27 and range is 1-25
								// 2. enter value = 27 and range is 26-50
								// 3. enter value = 55 and range is 51+
								if (upper != null && value >= lower) {
									// 1. 27>=25 , if 25-(1-1) = 25 * fee
									// 2. 27>=50, else 27 - (26-1) = 27-25 = 2 * fee
									Integer applicableUnits = (value >= upper) ? (upper - (lower - 1)) : (value - (lower - 1));
									totalFee += applicableUnits * fee;
									calculateFeeInfo = (calculateFeeInfo == null)
										? '(' + applicableUnits + ' * ' + fee + ')'
										: calculateFeeInfo + ' + (' + applicableUnits + ' * ' + fee + ')';
								} else if (upper == null && value >= lower) {
									// 3. 55>=51, 55-(51-1) = 55 - 50 = 5 * fee
									totalFee += (value - (lower - 1)) * fee;
									calculateFeeInfo = (calculateFeeInfo == null)
										? '(' + (value - (lower - 1)) + ' * ' + fee + ')'
										: calculateFeeInfo + ' + (' + (value - (lower - 1)) + ' * ' + fee + ')';
								}
							} else {
								// No range, flat per unit fee
								// if no range then value * fee
								totalFee += value * fee;
								calculateFeeInfo = (calculateFeeInfo == null)
									? '(' + value + ' * ' + fee + ')'
									: calculateFeeInfo + ' + (' + value + ' * ' + fee + ')';
							}
						}
					}
				}

				// Store calculated fee
				serviceItem.put('CalculatedFee', totalFee);
				serviceItem.put('CalculateFeeInfo', calculateFeeInfo);
			}

			outputs.put('calculateFee', calculateFee);
		} catch(Exception ex) {
			System.debug('Exception: ' + ex);
		}
		return true;
	}
}