// Upgrade NOTE: replaced tex2D unity_Lightmap with UNITY_SAMPLE_TEX2D

Shader "Universal Render Pipeline/parallaxShader"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _BaseColor("BaseColor",Color)=(1,1,1,1)
        _ParallaxMap("ParallaxMap",2D) = "black"{}
        _NormalMap("NormapMap",2D)="bump"{}
        height_scale("height_scale",Range(0,0.2))=0
        _Loop("Loop",Range(1,16))=1
        _AOlPow("AOPow",Float)=1
        _AOlSize("AOSize",Float)=1
        _AO("AO",Range(0,1))=1
    }
    SubShader
    {
        //Tags{"RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" "IgnoreProjector" = "True"}
        LOD 100

        Pass
        {

            Tags { "RenderType"="Opaque" "LightMode"="UniversalForward"}
            Blend SrcAlpha OneMinusSrcAlpha
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            // make fog work
            #pragma multi_compile_fog
			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS // 接受阴影
            #pragma multi_compile _ LIGHTMAP_ON
            #pragma multi_compile _ _NIGHT_MODE
            #include "MyLighting.hlsl"
            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float3 normal:NORMAL0;
                float4 tangent:TANGENT;
                float2 lightmapUV:TEXCOORD1;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                half fogCoord:TEXCOORD1;
                half4 shadowCoord:TEXCOORD7;
                float4 pos : SV_POSITION;
                float2 lightmapUV:TEXCOORD6;
                float3 tangent:TEXCOORD2;
                float3 normal:NORMAL0;
                float3 bnormal : TEXCOORD3;
                float3 worldPos : TEXCOORD4;
                float3 worldNormal:TEXCOORD5;
                
            };
CBUFFER_START(UnityPerMaterial)
            sampler2D _MainTex;
            half4 _BaseColor;
            float4 _MainTex_ST;
            sampler2D _ParallaxMap;
            float4 _ParallaxMap_ST;
            float height_scale;
            sampler2D _NormalMap;
            float4 _NormalMap_ST;
            int _Loop;
            float _AOlPow;
            float _AOlSize;
            float _AO;
CBUFFER_END
            half4 _CharaPosition;
            half4 _ShadowColor;
            float _ShadowMaxDistance;
            //视差遮蔽映射
            float2 ParallaxMapping(float2 texCoords,float3 viewDir,float3 normal)
            {
            
                const float minLayers = 4;
                float maxLayers = max(_Loop,4);
                
                float numberLayers = lerp(minLayers,maxLayers,abs(dot(normal,viewDir)));
                
                numberLayers =_Loop;
                float layerDepth = 1.0/numberLayers;
                float currentLayerDepth = 0.0;
                float2 p = viewDir.xy/viewDir.z *height_scale;
                float2 deltaTexCoords = p/numberLayers;
            
                float2  currentTexCoords     = texCoords;
                float currentDepthMapValue = tex2D(_ParallaxMap, currentTexCoords).r;

                while(currentLayerDepth < currentDepthMapValue)
                {
                    currentTexCoords -= deltaTexCoords;
                    currentDepthMapValue = tex2Dlod(_ParallaxMap, float4(currentTexCoords,0,0)).r;
                    currentLayerDepth += layerDepth;  
                }
                
                float2 prevTexCoords = currentTexCoords+deltaTexCoords;
                float afterDepth = currentDepthMapValue -currentLayerDepth;
                float beforeDepth = tex2Dlod(_ParallaxMap,float4(prevTexCoords,0,0)).r-currentLayerDepth+layerDepth;

                float weight = afterDepth/(afterDepth - beforeDepth);
                float2 fianlTexCoords = prevTexCoords *weight + currentTexCoords*(1.0 - weight);
                return fianlTexCoords;
            }
            
            v2f vert (appdata v)
            {
                v2f o;
                o.worldPos = mul(unity_ObjectToWorld,v.vertex).xyz;
                o.pos = mul(UNITY_MATRIX_VP,float4(o.worldPos,1));
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.normal = normalize(v.normal);
                o.tangent = normalize(v.tangent.xyz);
                o.bnormal = cross(o.normal,o.tangent)*v.tangent.w;
                
                o.worldNormal = mul(v.normal,(float3x3)unity_WorldToObject).xyz;
                o.lightmapUV = v.lightmapUV;
                o.fogCoord = ComputeFogFactor(o.pos.z);
                o.shadowCoord = TransformWorldToShadowCoord(o.worldPos);
                return o;
            }

            
            
            float4 frag (v2f i) : SV_Target
            {
                float3 viewDir_world = normalize(_WorldSpaceCameraPos.xyz-i.worldPos.xyz);
                float3 viewDir_obj = mul(unity_WorldToObject,float4(viewDir_world,0)).rgb;
                float3 worldNormal = normalize(i.worldNormal);
                float3x3 tbn_T = float3x3(i.tangent,i.bnormal,i.normal);
                float3 viewDir_T = mul(tbn_T,viewDir_obj);
                float3 object_LightDir = mul((float3x3)unity_WorldToObject,_MainLightPosition.xyz).rgb;
                float3 lightPos_T = normalize(mul(tbn_T,object_LightDir));
                float3 H = normalize(lightPos_T+viewDir_T);
        
                float2 parallaxUV = ParallaxMapping(i.uv*_ParallaxMap_ST.xy+_ParallaxMap_ST.zw,viewDir_T,i.normal);
                // if(parallaxUV.x>1.0||parallaxUV.y>1.0||parallaxUV.x<0.0||parallaxUV.y<0.0)
                // {
                //     discard;
                // }
                float4 ao = 1-tex2D(_ParallaxMap,parallaxUV).r;
                half3 v =normalize(GetCameraPositionWS()-i.worldPos.xyz);
                half NdotV = pow(saturate(1-dot(worldNormal,viewDir_world)),_AOlPow)*_AOlSize;
                ao = lerp(ao,1,NdotV);
                half4 col = tex2D(_MainTex, parallaxUV/_ParallaxMap_ST.xy-_ParallaxMap_ST.zw)*_BaseColor;


                float3 normal = UnpackNormal(tex2D(_NormalMap,parallaxUV));
                normal.y*=-1;
                half NdotL = saturate(dot(normal,lightPos_T));

                // half F = pow(1-saturate(dot(i.worldNormal,viewDir_world)),_FresnelPow)*_FresnelSize;
                half3 SH = SampleSH(normal);
                half4 decodeInstructions = half4(LIGHTMAP_HDR_MULTIPLIER, LIGHTMAP_HDR_EXPONENT, 0.0h, 0.0h);

                half3 lightmap = float3(0,0,0);
#ifdef LIGHTMAP_ON                
                lightmap = SampleLightmap(i.lightmapUV*unity_LightmapST.xy+unity_LightmapST.zw,normal);
#else
                lightmap = SampleSH(i.worldNormal);
#endif
                
                                                                        
                half atten = MainLightRealtimeShadow(i.shadowCoord);
                half3 LColor = _MainLightColor;
                half4 finalColor = 1;
                col = lerp(col,col*ao,_AO);
                
                finalColor.rgb = col.rgb*NdotL*atten*LColor.rgb
                                // +F*0
                                +lightmap*col.rgb
                ;

            #ifdef _NIGHT_MODE
	            float4 charaPos = _CharaPosition;
	            float3 worldPos = i.worldPos.xyz;
	            float dis = 1-pow(saturate(distance(charaPos.xyz,worldPos)/_ShadowMaxDistance),charaPos.a);
	            float3 shadowColor = lerp(1,_ShadowColor.rgb,1-dis);
	            finalColor.rgb =finalColor.rgb*shadowColor;
            #endif

                finalColor.rgb = MixFog(finalColor.rgb,i.fogCoord);

                return finalColor;
            }
            ENDHLSL
        }
    }
    //FallBack "VertexLit"
    CustomEditor "MyFXShaderEditor"
}
