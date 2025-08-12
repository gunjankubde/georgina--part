/**
* @File Name : DocumentDataController.cls
* @Description :
* @Author : Chitti Priya
* @Last Modified By : Chitti Priya
* @Last Modified On : June 26, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | June 26, 2025 | Chitti Priya  | Initial Version
**/

global class DTS_DocumentDataController implements omnistudio.VlocityOpenInterface{

// These maps will be used in test context to inject fake/mock data
    @TestVisible private static List<DocumentCategory> mockCategoryList = null;
    @TestVisible private static List<DocumentCategoryDocumentType> mockTypeList = null;

	// Main method invoked by OmniStudio that routes execution to specific methods based on methodName
	public Boolean invokeMethod(String methodName, Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
		// Checkking method name for First Select Element
		if (methodName.equals('PopulateDocumentCategoryPicklistValues')) {
			// Call the method that populates picklist values for Document Category
			PopulateDocumentCategoryPicklistValues(input, outMap, options);
		}
		else if (methodName.equals('PopulateDocumentTypePicklistValues')) {
			// Call the method that populates picklist values for Document Category
			PopulateDocumentTypePicklistValues(input, outMap, options);
		} 
		return true;
	}

// Method to fetch all DocumentCategory records and format them into a list of name/value pairs
	public void PopulateDocumentTypePicklistValues(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
		List<Map<String, String>> valueList = new List<Map<String, String>>();
		String documentCategory = input.containsKey('documentCategory') ? (String)input.get('documentCategory') : '';
		// Run SOQL query to retrieve all DocumentCategory records
		List<DocumentCategoryDocumentType> categories = getTypeQuery(documentCategory);

		// // For each category, create a map with 'name' = Id and 'value' = MasterLabel
		for (DocumentCategoryDocumentType cat : categories) {
			Map<String, String> valueMap = new Map<String, String>();
			valueMap.put('documentType', cat.documenttype.masterlabel);      
			//Map<String, String> valueMap1 = new Map<String, String>();         
			//valueMap1.put('documentType', categories[1].documenttype.masterlabel);     
			valueList.add(valueMap);                    
			//valueList.add(valueMap1); 
		}

		// Put the final list of options into the output map under the key 'options'
		//outMap.put('documentType', );
		outMap.put('', valueList);
	}

	// Method to fetch all DocumentCategory records and format them into a list of name/value pairs
	public void PopulateDocumentCategoryPicklistValues(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
		List<Map<String, String>> valueList = new List<Map<String, String>>();

		// Run SOQL query to retrieve all DocumentCategory records
		List<DocumentCategory> categories = getALlCategoryQuery();

		// For each category, create a map with 'name' = Id and 'value' = MasterLabel
		for (DocumentCategory cat : categories) {
			Map<String, String> valueMap = new Map<String, String>();
			valueMap.put('name', cat.MasterLabel);               
			valueMap.put('value', cat.MasterLabel);     
			valueList.add(valueMap);                    
		}
system.debug('cat'+valueList);
		// Put the final list of options into the output map under the key 'options'
		outMap.put('options', valueList);
	}

    // Helper method to retrieve all DocumentCategory records via SOQL
	@TestVisible
	public static List<DocumentCategory> getALlCategoryQuery() {
		if (mockCategoryList != null) return mockCategoryList;
		return [
			SELECT 
				Id, 
				DeveloperName,
				MasterLabel 
			FROM 
				DocumentCategory
		];
	}

	@TestVisible
	public static List<DocumentCategoryDocumentType> getTypeQuery(String documentCategory) {
		if (mockTypeList != null) return mockTypeList;
		return [
			SELECT documentcategory.masterlabel, documenttype.masterlabel, id 
			FROM DocumentCategoryDocumentType 
			WHERE DocumentCategory.MasterLabel = :documentCategory LIMIT 50000
		];
	}
}