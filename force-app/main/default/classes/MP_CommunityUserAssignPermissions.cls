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
public without sharing class MP_CommunityUserAssignPermissions {

    @InvocableMethod(label = 'Community User Permission Assignment')
    public static void assignPermission(AssignPermissionFlowInput[] inputs) {
        for (AssignPermissionFlowInput ino : inputs) {
            assignPermission(ino.userId);
        }
    }

    public static void assignPermission(String userId) {
        try {
            if (userId != null) {
                assignPermissions(userId);
            }
        } catch (Exception ex) {
            system.debug('assignPermission Failed' + ex.getMessage());
        }
    }

    private static void assignPermissions(String userId) {  
        List<Id> existingPS = new List<Id>();
        List<String> psNames = MP_SiteLoginUtilities.getMunipaasSettingStringsByCategory('Guest Permission Sets');
        List<PermissionSetAssignment> newPermission = new List<PermissionSetAssignment>();
        List < PermissionSet > lstPermsNeeded = [SELECT Id FROM PermissionSet WHERE Name IN :psNames ];
        system.debug('MP_CommunitySocialAuthenticationProvider.assignPermissions psNames' + psNames);
        //system.debug('MP_CommunitySocialAuthenticationProvider.assignPermissions Site.getName()' + Site.getName());
        system.debug('MP_CommunitySocialAuthenticationProvider.assignPermissions lstPermsNeeded' + lstPermsNeeded);
        for (PermissionSetAssignment r: [SELECT Id, PermissionSetId, PermissionSetGroupId, AssigneeId FROM PermissionSetAssignment where AssigneeId =: userId]) 
            existingPS.add(r.PermissionSetId);        
        
        for (PermissionSet r : lstPermsNeeded) {
            if (!existingPS.contains(r.Id)) {
                PermissionSetAssignment permi = new PermissionSetAssignment();
                permi.AssigneeId = userId;
                permi.PermissionSetId = r.Id;
                newPermission.add(permi);
            }
        }
        try {
            if (newPermission.size() > 0) {
                upsert newPermission;
            }
        } catch (Exception e) {
            system.debug('MP_CommunityUserAssignPermissions.assignPermissions(): userId: ' + userId + ' Message  :' + e.getMessage());
        }
    }

    public class AssignPermissionFlowInput {
        @InvocableVariable(label='User Id' description='User you need to assign permissions to')
        public String userId;
        @InvocableVariable(label='Site' description='TODO')
        public String siteName;
    }
}