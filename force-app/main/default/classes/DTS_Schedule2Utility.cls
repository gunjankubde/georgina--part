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
 * @last modified on  : 12-07-2025
 * @last modified by  : Manjot Singh
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   12-07-2025   Manjot Singh   Initial Version
**/
global with sharing class DTS_Schedule2Utility implements Callable {
    
    global Object call(String action, Map<String, Object> args) {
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
            if(methodName.equals('addSupervisorInformation')) {
                addSupervisorInformation(input, output);
            } else {
                output.put('result', '');
            }
        } catch (Exception e){
            return false;
        }
        return result;
    }

    private void addSupervisorInformation(Map<String, Object> input, Map<String, Object> output) {
        try {
            system.debug('Test#'+input);
            String sectionOrder = String.valueOf(input.get('SectionOrder')); 
            String applicationId = String.valueOf(input.get('ApplicationId')); 
            
            Object supervisorsRaw = input.get('Supervisors'); 
            String supervisorsJson = JSON.serialize(supervisorsRaw);
            List<Object> supervisors;
            if (supervisorsJson.startsWith('[')) {
                supervisors = (List<Object>) input.get('Supervisors');
            } else {
                supervisors = new List<Object> { supervisorsRaw };
            }

            List<Map<String,String>> supervisorList = new List<Map<String,String>>();
            Integer order = 0;
            for (Object supervisorObj : supervisors) {
                Map<String, Object> supervisor = (Map<String, Object>) supervisorObj;
                for (String key : supervisor.keySet()) {
                    Map<String, String> entry = new Map<String, String>();
                    entry.put('ApplicationId', applicationId);
                    entry.put('Order', String.valueOf(order + 1));
                    entry.put('Question', key +' ' + ((order+2)/2));
                    entry.put('DataType', 'Text');
                    entry.put('SectionName', 'Qualified supervisor information');
                    entry.put('SectionOrder', sectionOrder);
                    entry.put('AnswerText', String.valueof(supervisor.get(key)));
                    supervisorList.add(entry);
                    order++;
                }
            }

            output.put('SupervisorList', supervisorList);
        } catch(exception e){
            
        }
    }
}