/* Copyright (c) 2023, MuniPaaS Corporation, All rights reserved.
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
 * @File Name          : MP_EsriSpatialQueryResponse.cls
 * @Description        : 
 * @Author             : Deep Desai
 * @Group              : 
 * @Last Modified By   : MuniPaaS Corporation
 * @Last Modified On   : 10-01-2023
 * @Modification Log   : 
 * Ver       Date                       Author                    Modification
 * 1.0       Wed Apr 05 2023            Deep Desai                Initial Version
 * 1.1       Mon Aug 21 2023            Deep Desai                Fix geometry Variable, for retrungeometry=true in spatial query
 * 1.2                                  Anesh Mistry              Added geometry back
 ***/
public class DTS_EsriSpatialQueryResponse {
    @AuraEnabled
    public String displayFieldName { get; set; }

    @AuraEnabled
    public List<Feature> features { get; set; }

    @AuraEnabled
    public PolygonFeatures ploygonFeatures { get; set; }

    
    public DTS_EsriSpatialQueryResponse(string response) {
        Map<String, Object > r = (Map<String, Object >)JSON.deserializeUntyped(response);
        if(r.get('geometryType') == 'esriGeometryPolygon'){
            this.ploygonFeatures = (PolygonFeatures)JSON.deserialize(response, PolygonFeatures.class);
        }
    }

    public class PolygonFeatures {
        public List<PolygonFeature> features { get; set; }
    }


    public class Feature {
        @AuraEnabled public Map<String,String> attributes { get; set; }
        @AuraEnabled public Map<String,String> geometry { get; set; }
    }

    public class PolygonFeature {
        @AuraEnabled public Map<String,String> attributes { get; set; }
        @AuraEnabled public PolygonGeometry geometry { get; set; }
    }

    public class PolygonGeometry {
        public List<List<List<Double>>> rings { get; set; }
    }

    public class polylineGeometry {
        public List<List<List<Double>>> paths { get; set; }
    }

    public class pointGeometry {
        public Double x { get; set; }
        public Double y { get; set; }
    }

    public class SpatialReference {
        public Integer wkid { get; set; }
    }

    public class BufferPolygonGeometry {
        public List<PolygonGeometry> geometries;
    }
}



// public class DTS_EsriSpatialQueryResponse { 
//     @AuraEnabled
//     public string displayFieldName {get;set;}

//     @AuraEnabled
//     public List<Feature> features {get;set;}

//     public class Feature {
//         @AuraEnabled public Map<String,String> attributes  {get;set;}
//         @AuraEnabled public Map<String,String> geometry  {get;set;}
//     }

//     public class GeometryResponse {
//         public List<Geometry> geometries;
//     }

//     public class Geometry {
//         public List<List<List<Double>>> rings;
//         public SpatialReference spatialReference;
//     }

//     public class SpatialReference {
//         public Integer wkid;
//     }

//     public class polygonGeometry {
//         public List<List<List<Double>>> rings;
//         public SpatialReference spatialReference;
//     }

//     public class pointGeometry {
//         public List<List<List<Double>>> rings;
//         public SpatialReference spatialReference;
//     }

// }