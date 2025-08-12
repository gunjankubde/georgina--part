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
 * 1.0   25-03-2025   Manjot Singh   Initial Version
**/
public class DTS_CoApplicantParser {


    public class DesrializedCoApplicantData {
        public List<CoApplicant> CoApplicantList; 
        public String ApplicationId;
    }

    public class CoApplicant {
        public String CoApplicantPhone;
        public String CoApplicantLastName;
        public String CoApplicantEmail;
        public String CoApplicantFirstName;
        public List<String> CoApplicantTypeBlock;
        public CoApplicantAddress CoApplicantAddress; 
    }
    public class CoApplicantAddress {
        public String CoApplicantStreetNumber;
        public String CoApplicantStreetName;
        public String CoApplicantMunicipality;
        public String CoApplicantProvince;
        public String CoApplicantPostalCode;
        public String CoApplicantUnitNumber;
    }

    public static DesrializedCoApplicantData parse(String jsonInput) {
        DesrializedCoApplicantData data = new DesrializedCoApplicantData();
        
        Map<String,Object> wrapper = (Map<String,Object>)JSON.deserializeUntyped(jsonInput);
        //Object coApplicantsRaw = wrapper.CoApplicantData.CoApplicants;
        String applicationId = (String)wrapper.get('ApplicationId');
        
        Object coApplicantsRaw = wrapper.get('CoApplicants'); 
        String coAppJson = JSON.serialize(coApplicantsRaw);
        List<CoApplicant> coApplicantList;

        if (coAppJson.startsWith('[')) {
            coApplicantList = (List<CoApplicant>)JSON.deserialize(coAppJson, List<CoApplicant>.class);
        } else {
            CoApplicant singleCoApp = (CoApplicant)JSON.deserialize(coAppJson, CoApplicant.class);
            coApplicantList = new List<CoApplicant>{ singleCoApp };
        }

        data.CoApplicantList = coApplicantList;
        data.ApplicationId = applicationId;

        return data;
    }
}