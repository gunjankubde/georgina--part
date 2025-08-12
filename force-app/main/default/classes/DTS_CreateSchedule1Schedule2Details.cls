/**
 * 
 * Copyright (c) 2022, MuniPaaS Corporation, All rights reserved.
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
 * @author            : Manjot Singh
 * @group             : 
 * @last modified on  : 25-03-2025
 * @last modified by  : Manjot Singh
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   12-05-2025   Manjot Singh   Initial Version
**/
global without sharing class DTS_CreateSchedule1Schedule2Details implements Callable {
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
            if(methodName.equals('createApplicationDetails')) {
                createApplicationDetails(input, output);
            } else {
                output.put('result', '');
            }
        } catch (Exception e){
            return false;
        }
        return result;
    }

    private void createApplicationDetails(Map<String, Object> input, Map<String, Object> output) {
        DTS_ScheduleParser.Root parsedData = DTS_ScheduleParser.parse(input);
        List<DTS_ScheduleParser.Designer>  designers = parsedData.Schedule1Info.Designer; 
        List<DTS_ScheduleParser.QualifiedSupervisorInformation>  supervisorInformationList = parsedData.Schedule2Info.QualifiedSupervisorInformation; 
        List<DTS_ApplicationDetail__c> applicationDetails = new List<DTS_ApplicationDetail__c>();
        system.debug('Test#'+parsedData.ApplicationId);
        Integer count = 1;
        Integer numberOfQuestions = 14;
        for(DTS_ScheduleParser.Designer designer : designers) {
            applicationDetails.add(createApplicationDetail('Designer '+count+' Name', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 1, 'Text', designer.DesignerName, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Firm', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 2, 'Text', designer.DesignerFirm, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Street', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 3, 'Text', designer.DesignerStreet, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Unit', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 4, 'Text', designer.DesignerUnit, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Lot', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 5, 'Text', designer.DesignerLot, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Municipality', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 6, 'Text', designer.DesignerMunicipality, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' PostalCode', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 7, 'Text', designer.DesignerPostalCode, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Province', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 8, 'Text', designer.DesignerProvince, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Email', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 9, 'Text', designer.DesignerEmail, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Telephone', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 10, 'Text', designer.DesignerTelephone, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' CellPhone', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 11, 'Text', designer.DesignerCellPhone, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' FaxPhone', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 12, 'Text', designer.DesignerFaxPhone, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Activities', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 13, 'Text', designer.DesignerActivities, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Designer '+count+' Description', 'Schedule1', 3, ((count - 1) * numberOfQuestions) + 14, 'LongText', null, designer.DesignerDescription, parsedData.ApplicationId));
            count++;
        }

        applicationDetails.add(createApplicationDetail('Is the installer of the sewage system engaged in the business of constructing on-site, installing, repairing, servicing, cleaning or emptying sewage systems, in accordance with Building Code Article 3.3.1.1, Division C?', 'Schedule2', 4, 1, 'Text', parsedData.Schedule2Info.SewageSystemInstallerKnown, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Name', 'Schedule2', 4,  2, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerName, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Firm', 'Schedule2', 4,  3, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerBCIN, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Street', 'Schedule2', 4,  4, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerStreet, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Unit', 'Schedule2', 4,  5, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerUnitNo, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Lot', 'Schedule2', 4,  6, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerLot, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Municipality', 'Schedule2', 4,  7, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerMunicipality, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer PostalCode', 'Schedule2', 4,  8, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerPostalCode, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Province', 'Schedule2', 4,  9, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerProvince, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Email', 'Schedule2', 4,  10, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerEmail, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer Telephone', 'Schedule2', 4,  11, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerTelephone, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer CellPhone', 'Schedule2', 4,  12, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerCellPhone, null, parsedData.ApplicationId));
        applicationDetails.add(createApplicationDetail('Installer FaxPhone', 'Schedule2', 4,  13, 'Text', parsedData.Schedule2Info.InstallerInformation.InstallerFax, null, parsedData.ApplicationId));
        
        count = 1;
        for(DTS_ScheduleParser.QualifiedSupervisorInformation supervisorInformation : supervisorInformationList) {
            applicationDetails.add(createApplicationDetail('Installer Supervisor '+count+' Name', 'Schedule2', 4, 13 + ((count - 1) * 2) + 1 , 'Text', supervisorInformation.QualifiedSupervisor, null, parsedData.ApplicationId));
            applicationDetails.add(createApplicationDetail('Installer Supervisor '+count+' Firm', 'Schedule2', 4, 13 + ((count - 1) * 2) + 2, 'Text', supervisorInformation.BuildingCodeIdentificationNumber, null, parsedData.ApplicationId));
            count++;
        }
        insert applicationDetails;
    }

    public static DTS_ApplicationDetail__c createApplicationDetail(String questionAsked, String section, Integer sectionOrder, Integer order, String dataType, String answerText, String answerLong, String applicationId){
        system.debug('Test#'+questionAsked);
        DTS_ApplicationDetail__c applicationDetail = new DTS_ApplicationDetail__c();
        if(questionAsked != null && questionAsked.length() > 80) {
            applicationDetail.Name = questionAsked.substring(0,80);
        } else {
            applicationDetail.Name = questionAsked;
        }
        
        applicationDetail.Question_Asked__c = questionAsked;
        applicationDetail.Section__c = section;
        applicationDetail.Section_Order__c = sectionOrder;
        applicationDetail.Order__c = order;
        applicationDetail.Data_Type__c = dataType;
        if(dataType == 'LongText'){
            applicationDetail.Answer_Long__c = answerLong;
            if(answerLong != null && answerLong.length() > 255) {
                answerText = answerLong.substring(0,255);
            } else {
                answerText = answerLong;
            }
            
        }
        applicationDetail.Answer_Text__c = answerText;
        applicationDetail.Application__c = applicationId;
        return applicationDetail;
    }
}