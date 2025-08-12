/**
* 
* Copyright (c) 2023, MuniPaaS Corporation, All rights reserved.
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
* @description       : Test Class
* @author            : Navin
* @group             : 
* @last modified on  : 23 Jan, 2024
* @last modified by  : Navin
* Modifications Log 
* Ver   Date            Author                      Modification
* 1.0   23 Jan, 2024   Navin (nw@munipaas.com)      Initial Version
* 
**/
@isTest
public class MP_LightningSelfRegisterControllerTest {
    @isTest
    public static void test01_selfRegister() {
        List<MP_LightningSelfRegisterController.FlowInput> flowInputRecList = new List<MP_LightningSelfRegisterController.FlowInput>();
        MP_LightningSelfRegisterController.FlowInput flowInputRec = new MP_LightningSelfRegisterController.FlowInput();
        flowInputRec.fname = 'test';
        flowInputRec.lname = 'test';
        flowInputRec.email = 'test@test.com';
        flowInputRec.phone = '12345678900';
        flowInputRecList.add(flowInputRec);
        
        MP_LightningSelfRegisterController.selfRegister(flowInputRecList);
        
        // Create object to call constructor
        MP_LightningSelfRegisterController obj = new MP_LightningSelfRegisterController();
    }
    
    @isTest
    public static void test02_smallMethods() {
        MP_LightningSelfRegisterController.isValidPassword('test@123', 'test');
        MP_LightningSelfRegisterController.isValidPassword('test@123', 'test123');
        MP_LightningSelfRegisterController.getExtraFields('PersonalInfo_EPIM');
        MP_LightningSelfRegisterController.setExperienceId(UserInfo.getUserId());
        MP_LightningSelfRegisterController.siteAsContainerEnabled(System.URL.getOrgDomainURL().toExternalForm());
        
        User currentUser = new User(Id= UserInfo.getUserId());
        MP_LightningSelfRegisterController.validatePassword(currentUser, 'test@123', 'test123');
    }
}