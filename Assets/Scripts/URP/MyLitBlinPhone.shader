Shader "Universal Render Pipeline/MyLitBlinPhone" {
	Properties
	{
		_MainTex("MainTex",2D) = "gary"{}
		_NormalTex("Normal",2D) = "gary"{}
		_BaseColor("BaseColor",Color) = (1,1,1,1)
		_AOStrength("Ao",Range(0,1)) = 0.5 
		_Specular("高光次幂",Range(0,50)) = 3
		_SpecularColor("高光颜色",color) = (1,1,1,1)
		_fresnelBase("fresnelBase", Range(0, 1)) = 0
		_fresnelScale("fresnelScale", Range(0, 1)) = 0
		_fresnelIndensity("fresnelIndensity", Range(0, 20)) = 0


		[Toggle(_NORMALMAP)] _NORMALMAP("NORMALMAP", Float) = 1
		[Toggle(_RECEIVE_SHADOWS_OFF)] _RECEIVE_SHADOWS_OFF("OffReceiveShadows", Float) = 1
	}
		SubShader
		{
			Tags
			{
				"RenderPipeline" = "UniversalRenderPipeline"
				"RenderType" = "Opaque"
			}

			HLSLINCLUDE

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#pragma shader_feature _NORMALMAP
			#pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS // 多盏灯
			#pragma shader_feature _RECEIVE_SHADOWS_OFF
			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS // 接受阴影
			CBUFFER_START(UnityPerMaterial)

			float _AOStrength;
			float _Specular;
			float _fresnelBase;
			float _fresnelScale;
			float _fresnelIndensity;
			float4 _MainTex_ST;
			float4 __NormalTex_ST;
			float4 _BaseColor;
			float4 _SpecularColor;
			CBUFFER_END

			TEXTURE2D(_MainTex);
			SAMPLER(sampler_MainTex);

			TEXTURE2D(_NormalTex);
			SAMPLER(sampler_NormalTex);

			 struct a2v
			 {
				 float4 positionOS:POSITION;
				 float3 normalOS:NORMAL;
				 float4 tangentOS:TANGENT;
				 float2 uv:TEXCOORD;
			 };

			 struct v2f
			 {

				 float4 positionCS:SV_POSITION;
				 float2 uv:TEXCOORD;
				 float3 positionWS: TEXCOORD2;
				 float3 normalWS:TEXCOORD3;
				 float3 tangentWS : TEXCOORD4;
				 float3 viewDirWS:TEXCOORD5;
				 float3 bitangentWS:TEXCOORD6;
				 float4 shadowCoord: TEXCOORD7;
			 };

			 ENDHLSL

			 pass
			 {
				 HLSLPROGRAM
				 #pragma vertex VERT
				 #pragma fragment FRAG

					 half3 MyLightingPhysicallyBased2(half3 lightColor, half3 lightDirectionWS, half lightAttenuation, half3 normalWS, half3 viewDirectionWS)
				 {
					 half NdotL = saturate(dot(normalWS, lightDirectionWS));
					 half3 radiance = lightColor * (lightAttenuation * NdotL);
					 return  radiance * 100;
				 }

				 half3 MYLightingPhysicallyBased(Light light, half3 normalWS, half3 viewDirectionWS)
				 {
					 return MyLightingPhysicallyBased2(light.color, light.direction, light.distanceAttenuation * light.shadowAttenuation, normalWS, viewDirectionWS);
				 }
				 v2f VERT(a2v v)
				 {
					 v2f o = (v2f)0;
					 VertexPositionInputs vertexInput = GetVertexPositionInputs(v.positionOS.xyz);
					 VertexNormalInputs normalInput = GetVertexNormalInputs(v.normalOS, v.tangentOS);

					 o.uv = TRANSFORM_TEX(v.uv, _MainTex);
					 o.viewDirWS = GetCameraPositionWS() - vertexInput.positionWS;

					 o.normalWS = normalInput.normalWS;
					 //o.tangentWS = normalInput.tangentWS;
					 //real sign = v.tangentOS.w * GetOddNegativeScale();
					 o.tangentWS = normalInput.tangentWS;
					 o.bitangentWS = normalInput.bitangentWS;

					 o.positionWS = vertexInput.positionWS;
					 o.shadowCoord = GetShadowCoord(vertexInput);

					 o.positionCS = vertexInput.positionCS;
					 return o;
				 }

				 half4 FRAG(v2f i) :SV_TARGET
				 {
					 ////以下为Phong计算
		/*			 half3 lDirWs = normalize(_MainLightPosition.xyz);
					 half3 rLDirWs = normalize(reflect(-lDirWs,i.normalWS));
					 half spe = dot(i.viewDirWS, rLDirWs);
					 half4 specularColor = pow(spe,_Specular)*_SpecularColor;*/

					 /* 以下为BlinPhong计算*/

					half4 specGloss = SAMPLE_TEXTURE2D(_NormalTex, sampler_NormalTex, i.uv);
					float3 normalTS = specGloss.xyz;
					normalTS.xy = specGloss.xy * 2 - 1;
					normalTS.z = sqrt(1.0 - saturate(dot(normalTS.xy, normalTS.xy)));

					//float sgn = i.tangentWS.w;      // should be either +1 or -1
					//float3 bitangent = sgn * cross(i.normalWS.xyz, i.tangentWS.xyz);
		/*			half3 nDiwWs = TransformTangentToWorld(normalTS,
						half3x3(i.tangentWS.xyz, bitangent.xyz, i.normalWS.xyz));*/


					half3 nDiwWs = TransformTangentToWorld(normalTS, 
						half3x3(i.tangentWS.xyz, i.bitangentWS.xyz, i.normalWS.xyz));
					nDiwWs = NormalizeNormalPerPixel(nDiwWs);

					 half3 lDirWs = normalize(_MainLightPosition.xyz);
					 half3 hDirWS = normalize(lDirWs + i.viewDirWS);
					 half spe = max(dot(hDirWS, nDiwWs),0.02f);
					 half4 specularColor =pow(pow(spe,_Specular), _Specular) *_MainLightColor * _SpecularColor;

					 half4 mainColor = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv);

					 //half diff = max(0, dot(nDiwWs, lDirWs));

					 half4 color = (mainColor * _BaseColor * spe + specularColor)* _MainLightColor;
					
					 float fresnel = _fresnelBase + _fresnelScale * pow(1 - spe, _fresnelIndensity);
					 color.rgb += _MainLightColor * fresnel;

					 half3 oriColor = half3(0, 0, 0);
#ifdef _ADDITIONAL_LIGHTS
					 uint pixelLightCount = GetAdditionalLightsCount();
					 for (uint lightIndex = 0u; lightIndex < pixelLightCount; ++lightIndex)
					 {
						 Light light = GetAdditionalLight(lightIndex, i.positionWS);
						 oriColor += MYLightingPhysicallyBased(light,nDiwWs,i.viewDirWS);
					 }
#endif
					 Light mainLight = GetMainLight(i.shadowCoord);

					 color = half4((color + oriColor) * mainLight.shadowAttenuation, 1);
					 color = color * lerp(1, mainColor.a, _AOStrength);
					 color.a = 1;

					 return color;
				 }
				 ENDHLSL
			 }
			 Pass
			 {
			 Name "ShadowCaster"
			 Tags{"LightMode" = "ShadowCaster"}

			 ZWrite On
			 ZTest LEqual
			 ColorMask 0
			 Cull[_Cull]

			 HLSLPROGRAM
				 // -------------------------------------
				 // Material Keywords
				 //--------------------------------------
				 // GPU Instancing
				 //#include "Packages/com.unity.render-pipelines.universal/Shaders/LitInput.hlsl"
				 #include "MyShadowCasterPass.hlsl" 

				 #pragma multi_compile_instancing
				 #pragma vertex ShadowPassVertex
				 #pragma fragment ShadowPassFragment
				 ENDHLSL
			 }
		}
}
