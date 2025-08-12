public class DTS_ScheduleParser {

    public class Root {
        public Schedule1Info Schedule1Info { get; set; }
        public Schedule2Info Schedule2Info { get; set; }
        public String ApplicationId { get; set; }
    }

    public class Schedule1Info {
        public List<Designer> Designer { get; set; }
    }

    public class Designer {
        public String DesignerMunicipality { get; set; }
        public String DesignerEmail { get; set; }
        public String DesignerActivities { get; set; }
        public String DesignerName { get; set; }
        public String DesignerCellPhone { get; set; }
        public String DesignerFaxPhone { get; set; }
        public String DesignerPostalCode { get; set; }
        public String DesignerStreet { get; set; }
        public String DesignerLot { get; set; }
        public String DesignerTelephone { get; set; }
        public String DesignerFirm { get; set; }
        public String DesignerUnit { get; set; }
        public String DesignerProvince { get; set; }
        public String DesignerDescription { get; set; }
    }

    public class Schedule2Info {
        public String SewageSystemInstallerKnown { get; set; }
        public List<QualifiedSupervisorInformation> QualifiedSupervisorInformation { get; set; }
        public InstallerInformation InstallerInformation { get; set; }
    }

    public class QualifiedSupervisorInformation {
        public String BuildingCodeIdentificationNumber { get; set; }
        public String QualifiedSupervisor { get; set; }
    }

    public class InstallerInformation {
        public String InstallerUnitNo { get; set; }
        public String InstallerEmail { get; set; }
        public String InstallerBCIN { get; set; }
        public String InstallerName { get; set; }
        public String InstallerFax { get; set; }
        public String InstallerCellPhone { get; set; }
        public String InstallerProvince { get; set; }
        public String InstallerMunicipality { get; set; }
        public String InstallerStreet { get; set; }
        public String InstallerTelephone { get; set; }
        public String InstallerPostalCode { get; set; }
        public String InstallerLot { get; set; }
    }

    // Method to parse the JSON string into the Apex class
    public static Root parse(Map<String, Object> inputObject) {
        Root data = new Root();
        
        //Map<String,Object> inputObject = (Map<String,Object>)JSON.deserializeUntyped(jsonString);
        //Object coApplicantsRaw = inputObject.CoApplicantData.CoApplicants;
        String applicationId = (String)inputObject.get('ApplicationId');
        
        Map<String,Object> Schedule1InfoObject = (Map<String,Object>)inputObject.get('Schedule1Info'); 
        Object designerObject = Schedule1InfoObject.get('Designer');
        String designerJson = JSON.serialize(designerObject);
        List<Designer> designerList;

        if (designerJson.startsWith('[')) {
            designerList = (List<Designer>)JSON.deserialize(designerJson, List<Designer>.class);
        } else {
            Designer singleDesigner = (Designer)JSON.deserialize(designerJson, Designer.class);
            designerList = new List<Designer>{ singleDesigner };
        }
        Schedule1Info schedule1 = new Schedule1Info();
        schedule1.Designer = designerList;
        data.Schedule1Info = schedule1;
        data.ApplicationId = applicationId;

        Schedule2Info schedule2 = new Schedule2Info();
        
        Map<String,Object> Schedule2InfoObject = (Map<String,Object>)inputObject.get('Schedule2Info'); 
        Object supInformation = Schedule2InfoObject.get('QualifiedSupervisorInformation');

        String supJson = JSON.serialize(supInformation);
        List<QualifiedSupervisorInformation> supInfoList;

        if (supJson.startsWith('[')) {
            supInfoList = (List<QualifiedSupervisorInformation>)JSON.deserialize(supJson, List<QualifiedSupervisorInformation>.class);
        } else {
            QualifiedSupervisorInformation singleSup = (QualifiedSupervisorInformation)JSON.deserialize(supJson, QualifiedSupervisorInformation.class);
            supInfoList = new List<QualifiedSupervisorInformation>{ singleSup };
        }

        Map<String, Object> installerMap = (Map<String, Object>) Schedule2InfoObject.get('InstallerInformation');
        InstallerInformation installerInfo = (InstallerInformation) JSON.deserialize(JSON.serialize(installerMap), InstallerInformation.class);

        //InstallerInformation installerInfo = (InstallerInformation)Schedule2InfoObject.get('InstallerInformation');

        schedule2.InstallerInformation = installerInfo;
        schedule2.QualifiedSupervisorInformation = supInfoList;
        schedule2.SewageSystemInstallerKnown = (String)Schedule2InfoObject.get('SewageSystemInstallerKnown');

        data.Schedule2Info = schedule2;
        return data;
    }
}