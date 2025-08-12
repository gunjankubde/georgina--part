/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Thu Jul 17 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Thu Jul 17 2025           Deep Desai                   Initial Version
 ***/
public with sharing class DTS_ParcelOwnerService {

        public class DTS_ParcelOwner {
        public String ownerName;
        public String mailingStreet;
        public String mailingCity;
        public String mailingState;
        public String mailingPostalCode;
        public String arn;
        public String clientCode;
        public String objectId;
    }

    private static DTS_EsriSpatialQueryResponse.BufferPolygonGeometry createBuffer(String inputGeometry, string distance)  {
        // Build formMap
        Map<String, String> formMap = new Map<String, String>();
        formMap.put('geometries', EncodingUtil.urlEncode(inputGeometry, 'UTF-8'));
        formMap.put('inSR', '3857');
        formMap.put('outSR', '3857');
        formMap.put('distances', distance);
        formMap.put('unit', '9001');
        formMap.put('unionResults', 'true');
        formMap.put('geodesic', 'false');
        formMap.put('outfields', '*');
        formMap.put('f', 'json');

        DTS_LocationMapController.esriHTTPResponse res = DTS_LocationMapController.httpCalloutServicePost(
                'ArcGIS_Georgina', 
                '/arcgis/rest/services/Utilities/Geometry/GeometryServer/buffer',
                formMap,
                false,  // no token needed
                true,   // POST
                null,   // referer
                null    // token
            );

        if (res != null && res.code == '200' && res.response != null) {
            DTS_EsriSpatialQueryResponse.BufferPolygonGeometry geometries = (DTS_EsriSpatialQueryResponse.BufferPolygonGeometry) JSON.deserialize(res.response, DTS_EsriSpatialQueryResponse.BufferPolygonGeometry.class);
            return geometries;
        } else {
            System.debug('Buffer call failed: ' + (res != null ? res.response : 'NULL RESPONSE'));
            return null;
        }
    }

    private static List<DTS_ParcelOwner> getOwnersUsingSpatialQuery(String queryGeometry) {        
        //GET Owners from Buffer
        Map<String,String> spatialQueryFilter = new Map<String,String>();
        spatialQueryFilter.put('geometry', EncodingUtil.urlEncode(queryGeometry, 'UTF-8'));
        DTS_LocationMapController.esriHTTPResponse esriResponse = DTS_LocationMapController.spatialQueryResponseNoGeometry('ParcelOwnersMails', spatialQueryFilter);
        List<DTS_ParcelOwner> owners = new List<DTS_ParcelOwner>();
        if (esriResponse != null && esriResponse.code == '200') {
            for (DTS_EsriSpatialQueryResponse.Feature feature  : esriResponse.features) {
                Map<String, String> attrs = feature.attributes;
                DTS_ParcelOwner owner = new DTS_ParcelOwner();
                owner.ownerName = (String) attrs.get('Client_Name');
                owner.mailingStreet = (String) attrs.get('Mailing_Address_1');
                owner.mailingCity = parseMailingCity((String) attrs.get('Mailing_Address_3'));
                owner.mailingState = parseMailingState((String) attrs.get('Mailing_Address_3'));
                owner.mailingPostalCode = parsePostal((String) attrs.get('Mailing_Address_3'));
                owner.arn = (String) attrs.get('arn');
                owner.clientCode = (String) attrs.get('Client_code');
                owner.objectId = (String) attrs.get('OBJECTID');
                owners.add(owner);
            }
        } else {
            System.debug('Parcel query failed: ' + esriResponse?.code + ' -> ' + esriResponse?.response);
        }
        

        return owners;
    }

    private static String parseMailingCity(String addr3) {
        if (addr3 != null && addr3.contains(',')) {
            return addr3.split(',')[0].trim();
        }
        return null;
    }

    private static String parseMailingState(String addr3) {
        if (addr3 != null && addr3.contains(',')) {
            String[] parts = addr3.split(',');
            if (parts.size() > 1 && parts[1].contains(' ')) {
                return parts[1].trim().split(' ')[0];
            }
        }
        return null;
    }

    private static String parsePostal(String addr3) {
        if (addr3 != null && addr3.contains(' ')) {
            return addr3.substring(addr3.lastIndexOf(' ') + 1);
        }
        return null;
    }

    public static  List<DTS_ParcelOwner> getParcelOwners(Id applicationId, String distance) {
        List<DTS_ParcelOwner> parcelOwners = new List<DTS_ParcelOwner>();
        for(AuthApplicationAsset authAsset : [SELECT Id, RgltyAuthApplicationId, Asset.DTS_Roll_Number__c  FROM AuthApplicationAsset  WHERE RgltyAuthApplicationId =: applicationId]) {
            if(authAsset.Asset!= null && authAsset.Asset.DTS_Roll_Number__c != null) {
                Map<String,String> spatialQueryFilter = new Map<String,String>();
                spatialQueryFilter.put('WHERE', EncodingUtil.urlEncode('arn = \'' + authAsset.Asset.DTS_Roll_Number__c + '\'', 'UTF-8'));
                DTS_LocationMapController.esriHTTPResponse res = DTS_LocationMapController.spatialQueryResponsePolygon('AssementParcels', spatialQueryFilter);
                    
                Map<String,Object> requestBufferGeometry = new Map<String,Object>();
                requestBufferGeometry.put('geometryType', 'esriGeometryPolygon');
                requestBufferGeometry.put('geometries', new List<DTS_EsriSpatialQueryResponse.PolygonGeometry> { res.polygonFeatures.features[0].geometry });
                DTS_EsriSpatialQueryResponse.BufferPolygonGeometry bufferResponse = createBuffer(JSON.serialize(requestBufferGeometry), distance);
                if (bufferResponse == null || bufferResponse.geometries == null || bufferResponse.geometries.isEmpty()) {
                    continue;
                }

                DTS_EsriSpatialQueryResponse.PolygonGeometry bufferGeom = bufferResponse.geometries[0];
                String queryGeometry = JSON.serialize(bufferGeom);
                parcelOwners.addAll(getOwnersUsingSpatialQuery(queryGeometry));
            }
        }

        return parcelOwners;
    }
}