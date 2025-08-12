/*
 * 
 * @description          : 
 * @author             : MuniPaaS Corporation
 * @group              : 
 * @last modified on   : Mon Apr 28 2025
 * @last modified by   : MuniPaaS Corporation
 * Ver       Date                Author                    Modification
 * 1.0       Mon Apr 28 2025           Deep Desai                   Initial Version
 ***/
public with sharing class DTS_LocationMapController {

    private static Boolean DEBUGMODE = true;

    public class esriHTTPResponse {
        @AuraEnabled public string code {get;set;}
        @AuraEnabled public string response {get;set;}
        @AuraEnabled public List<DTS_EsriSpatialQueryResponse.Feature> features;
        @AuraEnabled public DTS_EsriSpatialQueryResponse.PolygonFeatures polygonFeatures;
    }

    public static esriHTTPResponse httpCalloutServicePost (String namedCredential, String path, Map<String,String> formMap, Boolean tokenNeeded, Boolean isPost, String client, String token) {
        
        esriHTTPResponse result = new esriHTTPResponse();
        Http action             = new Http();
        HttpRequest request     = new HttpRequest();
        Boolean hadToken        = token != null ? true : false;
        String formData         = '';
        String ep               = '';

        if (client == 'window.location.hostname') client = getHostName();

        List<NamedCredential> ncs = [SELECT Endpoint FROM NamedCredential WHERE DeveloperName = :namedCredential LIMIT 1];
        NamedCredential nc = new NamedCredential();
        if (ncs.size() > 0) nc = ncs[0];

        if (namedCredential != null) {
            ep = path.replace(nc.Endpoint, '');
            ep = 'callout:' + namedCredential +  ep;
            ep = ep.replace('//', '/');
            ep = ep.replace('//', '/');
        } else {
            ep = path;
        }

        if(DEBUGMODE) {    
            System.debug('MP_MappingServices:httpCalloutService:namedCredential ' + namedCredential);
            System.debug('MP_MappingServices:httpCalloutService:path ' + path);
            System.debug('MP_MappingServices:httpCalloutService:formMap ' + formMap);
            System.debug('MP_MappingServices:httpCalloutService:tokenNeeded ' + tokenNeeded);
            System.debug('MP_MappingServices:httpCalloutService:isPost ' + isPost);
            System.debug('MP_MappingServices:httpCalloutService:client ' + client);
            System.debug('MP_MappingServices:httpCalloutService:ep ' + ep);
            System.debug('MP_MappingServices:httpCalloutService:nc ' + nc);
            System.debug('MP_MappingServices:httpCalloutService:token ' + token);            
        }


        
        if (string.isNotBlank(client)) if (!client.startsWith('https://')) client = 'https://' + client;

        if (tokenNeeded && token == '!named') {
        //    formMap.put('token','{!$Credential.Password}');
        } else if (tokenNeeded && token != null) {
            formMap.put('token',token);
        } else if (tokenNeeded && token == null) {
            token = getArcGisToken(client);
            formMap.put('token',token);
        }
        
        for (String s : formMap.keySet()) formData += s + '=' + formMap.get(s) + '&';

        if (isPost) {
            request.setBody(formData);
            if(DEBUGMODE) {  
                System.debug('MP_MappingServices:httpCalloutService:isPost:reqBody  ' + request.getBody());
            }
        } else if (!isPost) {
            ep = ep + '?' + formData;
        }

        if (client != null) request.setHeader('Referer', client);
        
        request.setEndpoint(ep);
        request.setMethod( isPost ? 'POST' : 'GET' );
        if(DEBUGMODE) {
            System.debug('MP_MappingServices:httpCalloutService:CALL ep = ' + ep);
            System.debug('MP_MappingServices:httpCalloutService:CALL formData ' + formData);
        }

        HttpResponse response = action.send(request);
        if(DEBUGMODE) {
            System.debug('MP_MappingServices:httpCalloutService:CALL response ' + response.getStatusCode());
        }
        result.code = String.valueOf(response.getStatusCode());
        String s = response.getBody();
        if(DEBUGMODE) {
            System.debug('MP_MappingServices:httpCalloutService:isPost:responseBody  ' + s);
        }
        if(Test.isRunningTest()) {
            if(result.code == '200') {
                Object resJSON3 = (Object) JSON.deserializeUntyped(s);
                result.response = JSON.serialize(resJSON3);
            } 
        }
        if (!Test.isRunningTest()) {
            Map<String, Object> resJSON = (Map<String, Object>) JSON.deserializeUntyped(s);
            if (resJSON.containsKey('error')) {
                Map<String, Object> resJSON2 = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(resJSON.get('error')));
                result.code = String.valueof(resJSON2.get('code'));
                result.response = String.valueof(resJSON2.get('message'));
            }

            if(result.code == '200') {
                Object resJSON3 = (Object) JSON.deserializeUntyped(s);
                result.response = JSON.serialize(resJSON3);
            } else if (result.code == '498' && !hadToken){ 
                token = getArcGisTokenNoClient();
                esriHTTPResponse res = httpCalloutServicePost(namedCredential, path, formMap, tokenNeeded, isPost, client, token);
                result = res;
            } else if (result.response == null) {
                result.response = null;
            }
        }
        return result;
    }

    @AuraEnabled
    public static String getArcGisToken(string client) {
        return 'token';
    }

    public static String getArcGisTokenNoClient() {
        return 'token';
    }

    public static String getHostName() {
        String fullUrl = URL.getCurrentRequestURL().toExternalForm();
        if (String.isNotBlank(fullUrl)) {
            if (fullUrl.startsWith('https://')) {
                fullUrl = fullUrl.replaceFirst('https://', '');
            } else if (fullUrl.startsWith('http://')) {
                fullUrl = fullUrl.replaceFirst('http://', '');
            }

            if (fullUrl.endsWith('/')) {
                fullUrl = fullUrl.substring(0, fullUrl.length() - 1);
            }

            Integer slashIndex = fullUrl.indexOf('/');
            if (slashIndex > -1) {
                fullUrl = fullUrl.substring(0, slashIndex);
            }
    
            return fullUrl;
        }
    
        return null;
    }

    public static Boolean esriCheckInPolygon (Decimal lat, Decimal lon, String client) {
        Map<String,MuniPaaS_Setting__mdt> settings = DTS_Utilities.getMunipaasSettingsMapByCategory('Default');
        Map<String,NamedCredential> nc = getNC();

        Boolean ret = false;

        if (settings.containskey('mapArcGISCityBorder') && nc.containsKey('ArcGIS_CityBorder')) {
            if (settings.get('mapArcGISCityBorder').Text_Value_Long__c != '' && settings.get('mapArcGISCityBorder').Text_Value_Long__c != null) {
                Map<String,String> formMap = getParameters(settings.get('mapArcGISCityBorder').Text_Value_Long__c);
                formMap.put('geometry',EncodingUtil.urlEncode(lon.toPlainString() ,'UTF-8') + '%2C' + EncodingUtil.urlEncode(lat.toPlainString() ,'UTF-8'));
                esriHTTPResponse res = httpCalloutServicePost('ArcGIS_CityBorder', '/query', formMap, (nc.get('ArcGIS_CityBorder').PrincipalType == 'Anonymous' ? false : true) , true, client,settings.get('mapArcGISCityBorder').Text_Value__c);
                if (res.code == '200' ) {
                    Map<String, Object> listJson = (Map<String, Object>) JSON.deserializeUntyped(res.response);
                    ret = listJson.get('count') == 1 ? true : false;
                }
            } else {
                ret = true;
            }
        } else {
            ret = true;
        }
        return ret;
    }

    private static Map<String,String> getParameters(String vari) {
        Map<String,String> formMap = new Map<String,String>();
        for (String s : vari.split('&')) {
            formMap.put(s.split('=')[0],s.split('=').size() > 1 ? s.split('=')[1] : '');
        } 
        return formMap;
    }

    
    private static Map<String,NamedCredential> getNC () {
        Map<String,NamedCredential> nc = new Map<String,NamedCredential>();
        for (NamedCredential n : [SELECT 
                                        DeveloperName,
                                        Endpoint,
                                        Id,
                                        MasterLabel,
                                        PrincipalType 
                                    FROM 
                                        NamedCredential 
                                    WHERE 
                                        DeveloperName LIKE 'ArcGIS%']) nc.put(n.DeveloperName,n);
        return nc;
    }

    @AuraEnabled
    public static String mappingReverseGeocoder(Decimal lat, Decimal lon, String mode, String client) {
        Map<String,MuniPaaS_Setting__mdt> settings = DTS_Utilities.getMunipaasSettingsMapByCategory('Default');
        Map<String,NamedCredential> nc = getNC();
        if ((!settings.containskey('mapArcGISReverseGeocoder') || settings.get('mapArcGISCheckInRegion')?.Text_Value__c == 'true')) {
            if (esriCheckInPolygon(lat, lon, client) == false) return 'NOTINREGION';
        }

        if (settings.containskey('mapArcGISReverseGeocoder') && nc.containsKey('ArcGIS_Geocoder')) {
            if (settings.get('mapArcGISReverseGeocoder').Text_Value_Long__c != '' && settings.get('mapArcGISReverseGeocoder').Text_Value_Long__c != null) {
                Map<String,String> formMap = getParameters(settings.get('mapArcGISReverseGeocoder').Text_Value_Long__c);
                formMap.put('location',EncodingUtil.urlEncode(lon.toPlainString() ,'UTF-8') + '%2C' + EncodingUtil.urlEncode(lat.toPlainString() ,'UTF-8'));
                // string locParameter = '{"x": '+ lon.toPlainString() +', "y": ' + lat.toPlainString() + ',  "spatialReference": { "wkid": 4326, "latestWkid": 4326 }}';
                // formMap.put('location',EncodingUtil.urlEncode(locParameter,'UTF-8'));
                esriHTTPResponse res = httpCalloutServicePost('ArcGIS_Geocoder', '/reverseGeocode', formMap, (nc.get('ArcGIS_Geocoder').PrincipalType == 'Anonymous' ? false : true) , true, null, settings.get('mapArcGISReverseGeocoder').Text_Value__c);
                //System.debug('RevRETURN 1' + res);
                if (res.response == 'Unable to complete operation.' || res.code != '200' ) {
                    // USE WORLD?

                    esriHTTPResponse o = new esriHTTPResponse();
                    o.code = '200';
                    o.response = 'Unable to complete operation.';
                    o.features = null;
                    return o.response;

                    /*
                    Map<String,String> formMap2 = new Map<String,String>();
                    formMap2.put('f','pjson');
                    formMap2.put('langCode','en-US');
                    formMap2.put('featureTypes', 'StreetInt,StreetAddress,StreetName,Subaddress,PointAddress,Postal,Locality');
                    formMap2.put('location',EncodingUtil.urlEncode(lon.toPlainString(),'UTF-8') + '%2C' + EncodingUtil.urlEncode(lat.toPlainString(),'UTF-8'));
                    esriHTTPResponse res2 = httpCalloutServicePost('ArcGIS_Geocoder', '/reverseGeocode', formMap2, true, true, null, '!named');
                    return res2.response ;
                    */
                } else {
                    return res.response ;
                }
            } else {
                System.debug('ERROR: Reverse Geocoder settings does not exist' );
            }
        } else {
            System.debug('ERROR: Credential or Geocoder does not EXIST' );
        }
        return null;
    }


    @AuraEnabled
    public static String reverseGeocode(string lat, string lang) {
        lat = lat.replaceAll('[^0-9.-]', '');
        lang = lang.replaceAll('[^0-9.-]', '');
        //if (!Test.isRunningTest()) if ( esriCheckInPolygon(Decimal.ValueOf(lat), Decimal.ValueOf(lang), null) == false ) return 'NOTINREGION';
        String retString = mappingReverseGeocoder(decimal.valueOf(lat), decimal.valueOf(lang), null, null);
        //String retString = '';
        //NEED a ESRI CalloutOut.
        return retString;
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getMapConfig() {
        Map<String, MuniPaaS_Setting__mdt> settingMap = new Map<String, MuniPaaS_Setting__mdt>();
        for (MuniPaaS_Setting__mdt s : DTS_Utilities.getMunipaasSettingsByCategory('Default')) settingMap.put(s.DeveloperName, s);
        //Map<String, MuniPaaS_Setting__mdt> allMetadata = MuniPaaS_Setting__mdt.getAll();
        // for (MuniPaaS_Setting__mdt s : allMetadata.values()) {
        //     if(s.Category__c == 'Default') {
        //         settingMap.put(s.DeveloperName, s);
        //     }
        // }
        //Map<String,NamedCredential> nc = getNC();
        
        Map<String, Object> config = new Map<String, Object>();
        config.put('type', 'VFReady');
        config.put('defaultCenter', new List<Decimal>{ settingMap.get('DefaultLongtitude').Number_Value__c, settingMap.get('DefaultLatitude').Number_Value__c });
        config.put('defaultZoom', settingMap.get('mapMapDefaultZoom').Number_Value__c);
        config.put('minZoom', settingMap.get('mapMapMinZoom').Number_Value__c);
        config.put('maxZoom', settingMap.get('mapMapMaxZoom').Number_Value__c);
        config.put('showSearchBar', false);
        
        //Turn of world geocoder, only search the parcel layers, for address search accuracy.
        config.put('enableGlobalGeocoder', true);
        Map<String, Object> geocoder = new Map<String, Object>{
            'name' => 'World Geocoder',
        //     'url' => nc.get('ArcGIS_Geocoder').Endpoint,
            'url' => 'https://geocode.arcgis.com/arcgis/rest/services/World/GeocodeServer/',
            'placeholder' => 'Search global address',
            'outFields' => new List<String>{'Addr_type','Match_addr','StAddr','City'},
            'categories' => new List<String>{'Address','Intersection'},
            'distance' => 40000
        };

        // Map<String, Object> geocoder2 = new Map<String, Object>{
        //     'name' => 'Georgina Geocoder',
        // //     'url' => nc.get('ArcGIS_Geocoder').Endpoint,
        //     'url' => 'https://maps.georgina.ca/arcgis/rest/services/Geocode/dts_Geocoder/GeocodeServer',
        //     'placeholder' => 'Search Georgina address',
        //     'outFields' => new List<String>{'Match_addr'},
        //     'distance' => 40000
        // };


        config.put('worldGeocoderConfig', geocoder);
     
        List<Map<String, Object>> basemaps = new List<Map<String, Object>>();
        for (MP_Base_Map__mdt baseMap : [
            SELECT DeveloperName, MasterLabel, Type__c, Reference__c, MapArcGISAPIKey__c, Spatial_Reference__c, Internal_Name__c,DefaultZoom__c, MinZoom__c, MaxZoom__c
            FROM MP_Base_Map__mdt WHERE Active__c = true
        ]) {
            Boolean defaultMap = settingMap.get('mapDefaultBaseLayer').Text_Value__c == baseMap.DeveloperName ? true : false;
            Map<String, Object> basemapEntry = new Map<String, Object>();
            basemapEntry.put('id', baseMap.DeveloperName);
            basemapEntry.put('internalname', baseMap.Internal_Name__c);
            basemapEntry.put('name', baseMap.MasterLabel);
            basemapEntry.put('type', baseMap.Type__c);
            if (baseMap.MapArcGISAPIKey__c == true || baseMap.Reference__c.contains('OSM:') || baseMap.Reference__c.contains('ArcGIS:')) basemapEntry.put('apikey',  settingMap.get('mapArcGISAPIKey').Text_Value__c);
            basemapEntry.put('url', baseMap.Reference__c);
            basemapEntry.put('wkid', Decimal.valueOf(baseMap.Spatial_Reference__c));
            basemapEntry.put('minZoom', baseMap.MinZoom__c);
            basemapEntry.put('maxZoom', baseMap.MaxZoom__c);
            basemapEntry.put('defaultZoom', baseMap.DefaultZoom__c);
            basemapEntry.put('default', defaultMap );
            basemaps.add(basemapEntry);
        }
        config.put('basemaps', basemaps);
        
        List<Map<String, Object>> featureLayers = new List<Map<String, Object>>();
        for (MP_Mapping_Layers__mdt layer : [
             SELECT DeveloperName, Label, URL__c, Shape_Type__c, Min_Zoom__c,
                    Click_on_Map__c, Click_on_Asset__c, Click_on_Point__c, Clamp_To_Feature_Center__c, Show_on_Portal__c,
                    Require_Token__c, ID_Field__c, Pop_Up_Template_Title__c, Pop_Up_Template_Content__c, Attributes_To_Popup__c, Attributes_To_Store__c, Allow_Multiple_Asset_Selection__c, Use_for_Search__c, Search_Fields__c
             FROM MP_Mapping_Layers__mdt 
              WHERE URL__c != null
         ]) {
            Map<String, Object> layerEntry = new Map<String, Object>();
            layerEntry.put('id', layer.DeveloperName);
            layerEntry.put('title', layer.Label);
            layerEntry.put('url', layer.URL__c);
            layerEntry.put('geometryType', layer.Shape_Type__c);
            layerEntry.put('minZoom', 13);
            layerEntry.put('zoomLevel', layer.Min_Zoom__c);
            layerEntry.put('clickOnMap', layer.Click_on_Map__c);
            layerEntry.put('clickOnPoint', layer.Click_on_Point__c);
            layerEntry.put('idField', layer.ID_Field__c);
            layerEntry.put('searchFields', layer.Search_Fields__c != null ? new List<String>(layer.Search_Fields__c.split(',')) : new List<String>());
            layerEntry.put('assetStoreFields', layer.Attributes_To_Store__c != null ? new List<String>(layer.Attributes_To_Store__c.split(',')) : new List<String>());
             
            Map<String, Object> popUpTemplate = new Map<String, Object>();
            popUpTemplate.put('title', layer.Pop_Up_Template_Title__c);
            popUpTemplate.put('content', layer.Pop_Up_Template_Content__c);
            
            layerEntry.put('popupTemplate', popUpTemplate);
            layerEntry.put('clampToFeatureCenter', layer.Clamp_To_Feature_Center__c);
            layerEntry.put('queryOnly', !layer.Show_on_Portal__c);
            layerEntry.put('allowMultipleAssetSelection', layer.Allow_Multiple_Asset_Selection__c);
            layerEntry.put('useForSearch', layer.Use_for_Search__c);
            featureLayers.add(layerEntry);
        }

        // // if ( nc.get('ArcGIS_CityBorder').Endpoint != null ) {
        // //     Map<String, Object> layerEntryBoundry = new Map<String, Object>();
        // //     layerEntryBoundry.put('id', 'ArcGIS_CityBorder');
        // //     layerEntryBoundry.put('title', 'ArcGIS_CityBorder');
        // //     layerEntryBoundry.put('boundaryCheckOnly', true);
        // //     layerEntryBoundry.put('url', nc.get('ArcGIS_CityBorder').Endpoint);
        // //     layerEntryBoundry.put('paramstring', settingMap.get('mapArcGISCityBorder').Text_Value_Long__c);
        // //     featureLayers.add(layerEntryBoundry);
        // // }

        config.put('layers', featureLayers);
        return config;
    }


    @AuraEnabled
    public static List<DTS_EsriSpatialQueryResponse.Feature> getAddressDetails( string rollNumber ){
        Map<String,String> formMap = new Map<String,String>();
        formMap.put('where', EncodingUtil.urlEncode('ROLL_NUM = \'' + rollNumber + '\'','UTF-8'));
        formMap.put('text','');
        formMap.put('objectIds','');
        formMap.put('time','');
        formMap.put('timeRelation','esriTimeRelationOverlapsStartWithinEnd');
        formMap.put('geometryType','esriGeometryPolygon');
        formMap.put('inSR','4326');
        formMap.put('spatialRel','esriSpatialRelIntersects');
        formMap.put('distance','');
        formMap.put('units','esriSRUnit_Foot');
        formMap.put('relationParam','');
        formMap.put('outFields','*');
        formMap.put('returnGeometry','true');
        formMap.put('returnTrueCurves','false');
        formMap.put('maxAllowableOffset','');
        formMap.put('geometryPrecision','');
        formMap.put('outSR','4326');
        formMap.put('havingClause','');
        formMap.put('returnIdsOnly','false');
        formMap.put('returnCountOnly','false');
        formMap.put('groupByFieldsForStatistics','');
        formMap.put('outStatistics','');
        formMap.put('returnZ','false');
        formMap.put('returnM','false');
        formMap.put('gdbVersion','');
        formMap.put('historicMoment','');
        formMap.put('returnDistinctValues','false');
        formMap.put('resultOffset','');
        formMap.put('resultRecordCount','');
        formMap.put('returnExtentOnly','false');
        formMap.put('sqlFormat','none');
        formMap.put('datumTransformation','');
        formMap.put('parameterValues','');
        formMap.put('rangeValues','');
        formMap.put('quantizationParameters','');
        formMap.put('featureEncoding','esriDefault');
        formMap.put('f','pjson');

        //esriHTTPResponse res = httpCalloutServicePost('https://maps.georgina.ca/arcgis/rest/services/DTS/dts_Address_Geocoder_Table/FeatureServer/0', '/query', formMap, false , true, null , null);
        esriHTTPResponse res = httpCalloutServicePost('ArcGIS_Georgina', '/arcgis/rest/services/DTS/dts_Address_Geocoder_Table/FeatureServer/0/query', formMap, false , true, null , null);
        List<DTS_EsriSpatialQueryResponse.Feature> features = new List<DTS_EsriSpatialQueryResponse.Feature> ();
        DTS_EsriSpatialQueryResponse qr = (DTS_EsriSpatialQueryResponse)JSON.deserialize(res.response, DTS_EsriSpatialQueryResponse.Class);
        return qr.features;
    }

    @AuraEnabled
    public static List<AuthApplicationAsset> getAllAssets(string applicationId) {
        return [SELECT RgltyAuthApplicationId, Asset.Location.Latitude, Asset.Location.Longitude, Asset.DTS_Roll_Number__c FROM AuthApplicationAsset WHERE RgltyAuthApplicationId = :applicationId];
    }

     @AuraEnabled
    public static List<BusinessLicenseApplication> getApplication(string applicationId) {
        return [SELECT Id, DTS_Parcel_Information_JSON__c FROM BusinessLicenseApplication WHERE Id = :applicationId];
    }

    private static MP_Spatial_Query__mdt getSpatialQuery(String uniqueName) {
        return [SELECT
                Base_URL__c,
                Extra_Out_Fields__c,
                Fixed_Parameters__c,
                Key_Field__c,
                DeveloperName,
                Named_Credentials__c,
                TokenReferer_URL__c,
                Token_URL__c,
                Token_Required__c,
                FilterMethod__c
                FROM MP_Spatial_Query__mdt 
                WHERE DeveloperName =: uniqueName LIMIT 1];
    }

    private static String getTokenFromNamedCredentials(MP_Spatial_Query__mdt spatialQuery, Boolean includeReferer) {
        
        if (Test.isRunningTest()) {
            return 'test-token';
        }

        String token = '';
        String client = 'window.location.hostname';
        HttpRequest req = new HttpRequest();
        
        String ep = 'callout:' + spatialQuery.Named_Credentials__c +  spatialQuery.Token_URL__c;
        req.setEndpoint(ep);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        
        // Use referer-based authentication (update with your domain)
        String body = 'username={!$Credential.Username}&password={!$Credential.Password}&f=json';
        if(includeReferer) {
           body+= '&client=referer&referer=' + EncodingUtil.urlEncode(client, 'UTF-8');
        }
        req.setBody(body);
        
        Http http = new Http();
        HTTPResponse res = http.send(req);
        if (res.getStatusCode() == 200) {
            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            if (result.containsKey('token')) {
                token = (String) result.get('token');
                
            } else {
                System.debug('Token fetch error: ' + res.getBody());
            }
        } else {
            System.debug('Error: ' + res.getStatusCode() + ' - ' + res.getBody());
        }
        return token;
    }


    public static esriHTTPResponse spatialQueryResponsePolygon(String spatialQueryName, Map<String,String> queryFilter) {
        MP_Spatial_Query__mdt spatialQuery = getSpatialQuery(spatialQueryName);
        string token = null;
        if(spatialQuery.Token_Required__c) {
            token = getTokenFromNamedCredentials(spatialQuery, false);
            if(string.isBlank(token)) {
                throw new DTS_CustomException('Token is empty. Check the credentials.');
            }
            //formMap.put('token', token);
        }
        Map<String,String> formMap = buildSpatialQueryFormMap(spatialQuery, queryFilter);
        esriHTTPResponse res = httpCalloutServicePost(spatialQuery.Named_Credentials__c,
                                                        spatialQuery.Base_URL__c,
                                                        formMap,
                                                        spatialQuery.Token_Required__c, true,
                                                        'https://www.arcgis.com',
                                                        spatialQuery.Token_Required__c ? token : null);
        DTS_EsriSpatialQueryResponse qr = new DTS_EsriSpatialQueryResponse(res.response);
        if(qr != null && qr.ploygonFeatures != null) {
            res.polygonFeatures = qr.ploygonFeatures;
            res.response = '';
        }
        return res;
    }

    
    public static esriHTTPResponse spatialQueryResponseNoGeometry(String spatialQueryName, Map<String,String> queryFilter) {
        MP_Spatial_Query__mdt spatialQuery = getSpatialQuery(spatialQueryName);
        string token = null;
        if(spatialQuery.Token_Required__c) {
            token = getTokenFromNamedCredentials(spatialQuery, false);
            if(string.isBlank(token)) {
                throw new DTS_CustomException('Token is empty. Check the credentials.');
            }
            //formMap.put('token', token);
        }
        Map<String,String> formMap = buildSpatialQueryFormMap(spatialQuery, queryFilter);
        esriHTTPResponse res = httpCalloutServicePost(spatialQuery.Named_Credentials__c,
                                                        spatialQuery.Base_URL__c,
                                                        formMap,
                                                        spatialQuery.Token_Required__c, true,
                                                        'https://www.arcgis.com',
                                                        spatialQuery.Token_Required__c ? token : null);
        List<DTS_EsriSpatialQueryResponse.Feature> features = new List<DTS_EsriSpatialQueryResponse.Feature> ();
        DTS_EsriSpatialQueryResponse qr = (DTS_EsriSpatialQueryResponse)JSON.deserialize(res.response, DTS_EsriSpatialQueryResponse.Class);


        if(qr != null && qr.features != null) {
            res.features = qr.features;
            res.response = '';
        }
    
        return res;
    }


    private static  Map<String,String> buildSpatialQueryFormMap(MP_Spatial_Query__mdt spatialQuery, Map<String,String> queryFilter) {
        Map<String,String> formMap = new Map<String,String>();        
        List<string> params = spatialQuery.Fixed_Parameters__c.split('&');
            
        for(string param:params) {
            List<string> keyVal = param.split('=');
            if(keyVal.size() > 1) {
                formMap.put(keyVal[0], keyVal[1]);
                if(DEBUGMODE) {
                    System.debug('getSpatialQueryResponse       formMap' + keyVal[0] + ':' + keyVal[1] );
                }
            }
        }

        if (String.isNotBlank(spatialQuery.Extra_Out_Fields__c)) {
            formMap.put('outFields', spatialQuery.Extra_Out_Fields__c);
        }

        //Check for Geometry
        if(spatialQuery.FilterMethod__c == 'geometry' && queryFilter.get('geometry') != null) {
            formMap.put('geometry', queryFilter.get('geometry'));
        //check for where
        } else if(spatialQuery.FilterMethod__c.contains('WHERE:') && queryFilter.get('WHERE') != null) {
            string whereCondition = spatialQuery.FilterMethod__c.split(':')[1];
            if (queryFilter.get('WHERE').contains(whereCondition)) {
                formMap.put('Where', queryFilter.get('WHERE'));
            } else {
                throw new DTS_CustomException('WHERE is missing from filter');
            }
        } else {
            throw new DTS_CustomException('Something is missing from filter');

        }

        return formMap;
        
    }

 
}