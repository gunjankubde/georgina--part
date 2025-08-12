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
 * @author            : Anesh Mistry (anesh@akmware.com)
 * @group             : 
 * @last modified on  : 01-02-2022
 * @last modified by  : Anesh Mistry (anesh@akmware.com)
 * Modifications Log 
 * Ver   Date         Author                             Modification
 * 1.0   07-03-2021   Anesh Mistry (anesh@akmware.com)   Initial Version
**/
public class DTS_FlowActionSubFlowHandler {
    
    @InvocableMethod(label = 'Call Subflow')
    public static void callSubflow(FlowInput[] inputs) {
        
        for(FlowInput input : inputs) {
        System.debug('DTS_FlowActionSubFlowHandler.callSubflow flowApiName :' + input.flowApiName );
        System.debug('DTS_FlowActionSubFlowHandler.callSubflow flowNamespace :' + input.flowNamespace );
        System.debug('DTS_FlowActionSubFlowHandler.callSubflow inputVariablesJSON :' + input.inputVariablesJSON );
            Map<String,Object> inputVariablesMap = (Map<String,Object>)JSON.deserializeUntyped(input.inputVariablesJSON);
            startFlow(
                input.flowApiName,
                input.flowNamespace,
                inputVariablesMap
            );
        }
    }

    static void startFlow(String flowApiName, String namespace, Map<String,Object> inputVariablesMap) {
        Flow.Interview subflow;
        System.debug('DTS_FlowActionSubFlowHandler.startFlow flowApiName :' + flowApiName );
        System.debug('DTS_FlowActionSubFlowHandler.startFlow namespace :' + namespace );
        System.debug('DTS_FlowActionSubFlowHandler.startFlow inputVariablesMap :' + inputVariablesMap );
        if(String.isEmpty(namespace)) {
            subflow = Flow.Interview.createInterview(flowApiName, inputVariablesMap);
        } else {
            subflow = Flow.Interview.createInterview(namespace, flowApiName, inputVariablesMap);
        }
        subflow.start();
    }

    public class FlowInput {
        @InvocableVariable(label='JSON of Input Variables')
        public String inputVariablesJSON;

        @InvocableVariable(label='Flow API name' description='Make sure the flow is active.')
        public String flowApiName;

        @InvocableVariable(label='Flow Namespace' description='Leave blank if the flow does not have a namespace.')
        public String flowNamespace;
    }

}