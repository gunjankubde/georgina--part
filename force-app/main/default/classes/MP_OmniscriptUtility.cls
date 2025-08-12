/**
 * 
 * Copyright (c) 2024, MuniPaaS Corporation, All rights reserved.
 * 
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions 
 * are met:
 * 
 *  - Redistributions of source code must retain the above copyright 
 *    notice, this list of conditions and the following disclaimer.
 *  - Redistributions in binary form must reproduce the above copyright 
 *    notice, this list of conditions and the following disclaimer in 
 *    the documentation and/or other materials provided with the 
 *    distribution.
 *  - Neither the name of MuniPaaS Corporation nor the names of its 
 *    contributors may be used to endorse or promote products derived 
 *    from this software without specific prior written permission.
 * 
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS 
 * "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT 
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR 
 * A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT 
 * OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, 
 * SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT 
 * LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, 
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY 
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT 
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE 
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 * 
 * @description       : 
 * @author            : MuniPaaS Corporation
 * @group             : 
 * @last modified on  : 04-16-2024
 * @last modified by  : MuniPaaS Corporation
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   04-8-2025   MuniPaaS Corporation               Initial Version
**/
global with sharing class MP_OmniscriptUtility implements Callable {
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');
        system.debug('input ' + input);
        system.debug('output ' + output);
        system.debug('options ' + options);
        system.debug('action ' + action);

        return invokeMethod(action, input, output, options);
    }
    
    global boolean invokeMethod(String methodName, Map<String, Object> input, Map<String, Object> output, Map<String, Object> options) {

        Boolean result = true;
        
        try {
            if(methodName.equals('fileTypeValidation')) {
                fileTypeValidation(input, output);
            } else if(methodName.equals('fileUploadValidation')) {
                fileUploadValidation(input, output);
            } else if(methodName.equals('createShareRecords')){
                createShareRecords(input, output);
            } else if(methodName.equals('checkRequiredApplicant')){
                checkRequiredApplicant(input, output);
            } else if(methodName.equals('getApplicationUserInfo')){
                getApplicationUserInfo(input, output);
            } else {
                output.put('result', '');
            }
        } catch (Exception e)
        {
            return false;
        }
        return result;
    }
    // Pass 3 Additional Paramters from OmniScript
    // FileUploadNode:- File upload Step
    // FileNodes:- CSV of Names of File Upload Element
    // TypesAllowed:- CSV of allowed extensions
    private void fileTypeValidation(Map<String, Object> input, Map<String, Object> output) {
        List<String> validExt = new List<String>{'pdf'};
        List<String> filenames = new List<String>();
        system.debug('fileUploadValidation  input:' + JSON.serialize(input));
        String fileNodesCSV = input.containsKey('FileNodes') ? (String)input.get('FileNodes') : '';
        if(String.isBlank(fileNodesCSV)){
            return;
        }
        List<String> filesNode = fileNodesCSV.split(',');
        String typesAllowedCSV = input.containsKey('TypesAllowed') ? (String)input.get('TypesAllowed') : '';
        if(String.isNotBlank(typesAllowedCSV)){
            validExt = typesAllowedCSV.toLowerCase().split(',');
        }
        if (input.containsKey('FileUploadNode')) {
            Map<String, Object> docObj = (Map<String, Object>) input.get('FileUploadNode');
            System.debug('fileUploadValidation docObj: ' + docObj);
    
            for (String node : filesNode) {
                node = node.trim();
                if (docObj.containsKey(node)) {
                    Object nodeVal = docObj.get(node);
                    if (nodeVal instanceof List<Object>) {
                        List<Object> fileList = (List<Object>) nodeVal;
                        List<String> fileexts = new List<String>();
                        for (Object fileObj : fileList) {
                            Map<String, Object> fileMap = (Map<String, Object>) fileObj;
                            if (fileMap.containsKey('filename')) {
                                String filename = (String) fileMap.get('filename');
                                String ext = filename.substringAfterLast('.').toLowerCase();
                                filenames.add(filename);
                                fileexts.add(ext);
                                
                                System.debug('fileUploadValidation added file: ' + filename + ', ext: ' + ext);
                            }
                        }
                        system.debug('fileexts'+fileexts);
                        system.debug('fileexts'+validExt);
                        Boolean extvalid = false;
                        for (String ext : fileexts) {
                            if (!validExt.contains(ext)) {
                                extvalid = true;
                                break;
                            }
                        }
                        output.put(node+'Error', extvalid);
                    } else {
                        output.put(node+'Error', false);
                    }
                } else {
                    System.debug('fileUploadValidation: FileUploadNode missing key: ' + node);
                    output.put(node+'Error', false);
                }
            }
        }
        
    }

    private void createShareRecords(Map<String, Object> input, Map<String, Object> output) {
        List<String> validExt = new List<String>{'pdf'};
        List<String> filenames = new List<String>();
        system.debug('fileUploadValidation  input:' + JSON.serialize(input));
        String applicationId = input.containsKey('ApplicationId') ? (String)input.get('ApplicationId') : '';
        if(String.isBlank(applicationId)){
            return;
        }
        Database.executeBatch(new DTS_BusinessApplicationShareBatch(new List<Id>{(Id)applicationId}, 'ApplicationIds'));
        
    }

    private void fileUploadValidation(Map<String, Object> input, Map<String, Object> output) {
        List<String> validExt = new List<String>{'pdf', 'xlsx', 'xls','docx', 'shp', 'shx', 'dbf', 'mdg', 'dwg', 'dxf'};
        List<String> filenames = new List<String>();
        List<String> fileexts = new List<String>();
        system.debug('fileUploadValidation  input:' + input);
        
        String typesAllowedCSV = input.containsKey('TypesAllowed') ? (String)input.get('TypesAllowed') : '';
        if(String.isNotBlank(typesAllowedCSV)){
            validExt = typesAllowedCSV.toLowerCase().split(',');
        }

        if (input.containsKey('UploadDocuments')) {
            Map<String, Object> docObj = (Map<String,Object>) input.get('UploadDocuments');
            system.debug('fileUploadValidation  docObj:' + docObj);
            if (docObj.containsKey('Upload')) {
                ////////
                // RETURNING LIST AND MAP
                ////////
                if (this.isMap(docObj.get('Upload'))) {
                    Map<String, Object> uplObj = (Map<String, Object>) docObj.get('Upload');
                    system.debug('fileUploadValidation Map uplObj:' + uplObj);
                    if (uplObj.containsKey('FileUploadBlock')) {
                        Map<String, Object> uplBlockObj = (Map<String, Object>) uplObj.get('FileUploadBlock');
                        system.debug('FileUploadBlock  FileUploadBlockvvv :' + uplBlockObj );
                        if (uplBlockObj != null && uplBlockObj.containsKey('UploadFile')) {
                            List<Object> fileObj = (List<Object>) uplBlockObj.get('UploadFile');
                            system.debug('fileUploadValidation  fileObj:' + fileObj);
                            for (Object o1 : fileObj ){
                                Map<String, Object> filObj = (Map<String,Object>) o1;
                                system.debug('fileUploadValidation  filObj :' + filObj );
                                if (filObj.containsKey('filename')) {
                                    system.debug('fileUploadValidation  filename :' + filObj.get('filename') );
                                    String ii = (String) filObj.get('filename');
                                    fileexts.add(ii.substringAfterLast('.'));
                                    filenames.add(ii);
                                    system.debug('fileUploadValidation  adding  : ii 1 ' + ii );
                                }
                            }
                        }
                    }
                } else {
                    List<Object> uplObj = (List<Object>) docObj.get('Upload');
                    system.debug('fileUploadValidation  uplObj:' + uplObj);
                    for (Object o : uplObj ){
                        system.debug('fileUploadValidation  o :' + o );
                        Map<String, Object> filesObj = (Map<String,Object>) o;
                        system.debug('fileUploadValidation  filesObj :' + filesObj );
                        if (filesObj.containsKey('FileUploadBlock')) {
                            Map<String, Object> uplBlockObj = (Map<String, Object>) filesObj.get('FileUploadBlock');
                             system.debug('FileUploadBlock  FileUploadBlock :' + uplBlockObj );
                            if (uplBlockObj != null && uplBlockObj.containsKey('UploadFile')) {
                               
                                List<Object> fileObj = (List<Object>) uplBlockObj.get('UploadFile');
                                system.debug('fileUploadValidation  fileObj:' + fileObj);
                                for (Object o1 : fileObj ){
                                    Map<String, Object> filObj = (Map<String,Object>) o1;
                                    system.debug('fileUploadValidation  filObj :' + filObj );
                                    if (filObj.containsKey('filename')) {
                                        system.debug('fileUploadValidation  filename :' + filObj.get('filename') );
                                        String ii = (String) filObj.get('filename');
                                        fileexts.add(ii.substringAfterLast('.'));
                                        filenames.add(ii);
                                        system.debug('fileUploadValidation  adding  : ii 2 ' + ii );
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        Boolean extvalid = true;
        for (String s : fileexts) {
            if (!validExt.contains(s)) extvalid = false;
        }
        system.debug('fileUploadValidation  fileexts :' + fileexts );
        system.debug('fileUploadValidation  filenames :' + filenames );
        system.debug('fileUploadValidation  extvalid :' + extvalid );
        output.put('fileexts', fileexts);
        output.put('filenames', filenames);
        output.put('fileextValid', extvalid);
    }

    private void checkRequiredApplicant(Map<String, Object> inputJson, Map<String, Object> output) {
        try {
            String requiredApplicantType = (String)inputJson.get('RequiredApplicantType');
            if(String.isBlank(requiredApplicantType)){
                return;
            }
            List<String> regApplicantList = requiredApplicantType.split(';');
            
            Set<String> foundApplicantTypes = new Set<String>();
            // Get UserInfo
            Map<String, Object> userInfo = (Map<String, Object>)inputJson.get('UserInfo');
            // Get primary ApplicantType
            
            if (userInfo.containsKey('ApplicantType-Block')) {
                Map<String, Object> applicantTypeBlock = (Map<String, Object>)userInfo.get('ApplicantType-Block');
                foundApplicantTypes.add((String)applicantTypeBlock.get('ApplicantType'));
            }
            
            
            // Prepare co-applicant match flag
            Boolean coApplicantMatch = false;
            
            // Handle CoApplicants: can be object or list
            if (userInfo.containsKey('CoApplicants')) {
                Object coApplicantsObj = userInfo.get('CoApplicants');
                
                if (coApplicantsObj instanceof Map<String, Object>) {
                    // Single co-applicant
                    Map<String, Object> coApplicant = (Map<String, Object>)coApplicantsObj;
                    String coApplicantType = extractCoApplicantType(coApplicant);
                    
                    foundApplicantTypes.add(coApplicantType);
                    
                } else if (coApplicantsObj instanceof List<Object>) {
                    // Multiple co-applicants
                    List<Object> coApplicantList = (List<Object>)coApplicantsObj;
                    for (Object item : coApplicantList) {
                        Map<String, Object> coApplicant = (Map<String, Object>)item;
                        String coApplicantType = extractCoApplicantType(coApplicant);
                        foundApplicantTypes.add(coApplicantType);
                    }
                }
            }
            
            Boolean allFound = true;
            for (String required : regApplicantList) {
                if (!foundApplicantTypes.contains(required)) {
                    allFound = false;
                    break;
                }
            }
            // Return true if BOTH primary and at least one co-applicant match
            output.put('applicantDontMatch', !allFound);
            return;
        }catch (exception e){

        }
    }
    
    // Helper method to get CoApplicantType safely
    private static String extractCoApplicantType(Map<String, Object> coApplicant) {
        if (coApplicant != null && coApplicant.containsKey('CoApplicantType-Block')) {
            Map<String, Object> typeBlock = (Map<String, Object>)coApplicant.get('CoApplicantType-Block');
            return (String)typeBlock.get('CoApplicantType');
        }
        return null;
    }


    private static void getApplicationUserInfo(Map<String, Object> input, Map<String, Object> output) {
        Boolean IsUserExternalAgency = false;
        String applicationId = input.containsKey('ApplicationId') ? (String)input.get('ApplicationId') : '';
        if(!string.isBlank(applicationId)) {
            List<PublicApplicationParticipant> participants = [SELECT Id from PublicApplicationParticipant WHERE Contact__c  IN ( Select ContactId from User WHERE Id =: UserInfo.getUserId()) AND ApplicationId  = '0f0Aq0000003Ce9IAE' AND Role = 'External Agency'];
            if(!participants.isEmpty()){
                IsUserExternalAgency = true;
            }
        }
        output.put('IsUserExternalAgency', IsUserExternalAgency);
        return;
    }
    

    public Boolean isMap(Object obj) {
        String str = String.valueOf(obj);
        String firstCharacter = str.substring(0, 1);
        String lastCharacter = str.substring(str.length() - 1, str.length());
        return !(obj instanceof String)
            && '{'.equals(firstCharacter)
            && '}'.equals(lastCharacter);
    }

}