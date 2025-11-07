Shader "EZ/Particles/ModeLit" {
	Properties
	{
		_MainTex("MainTex",2D) = "gary"{}
		_BaseColor("BaseColor",Color) = (1,1,1,1)
		_Specular("高光次幂",Range(0,5)) = 3
		_SpecularColor("高光颜色",color) = (1,1,1,1)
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

			CBUFFER_START(UnityPerMaterial)
			float4 _MainTex_ST;
			half4 _BaseColor;
			half _Specular;
			half4 _SpecularColor;
			CBUFFER_END

			TEXTURE2D(_MainTex);
			SAMPLER(sampler_MainTex);

			 struct a2v
			 {
				 float4 vertex:POSITION;
				 float3 normal:NORMAL;
				 float2 uv:TEXCOORD;
				 float4 color : COLOR;
			 };

			 struct v2f
			 {

				 float4 pos:SV_POSITION;
				 float2 uv:TEXCOORD;
				 float4 color : COLOR;
				 float3 nDirWs:TEXCOORD1;
				 float3 viewDirWS:TEXCOORD3;
			 };

			 ENDHLSL

			 pass
			 {
				 HLSLPROGRAM
				 #pragma vertex VERT
				 #pragma fragment FRAG
				 v2f VERT(a2v v)
				 {
					 v2f o;
					 float3 worldPos = TransformObjectToWorld(v.vertex.xyz);
					 o.pos = TransformWorldToHClip(worldPos);
					 o.nDirWs = normalize(TransformObjectToWorldNormal(v.normal));
					 o.uv = TRANSFORM_TEX(v.uv,_MainTex);
					 o.viewDirWS = normalize(TransformWorldToViewDir(worldPos));
					 o.color = v.color;
					 return o;
				 }

				 half4 FRAG(v2f i) :SV_TARGET
				 {
					 ////以下为Phong计算
		/*			 half3 lDirWs = normalize(_MainLightPosition.xyz);
					 half3 rLDirWs = normalize(reflect(-lDirWs,i.nDirWs));
					 half spe = dot(i.viewDirWS, rLDirWs);
					 half4 specularColor = pow(spe,_Specular)*_SpecularColor;*/

					 /* 以下为BlinPhong计算*/
					 half3 nDiwWs = normalize(i.nDirWs);
					 half3 lDirWs = normalize(_MainLightPosition.xyz);
					 half3 hDirWS = normalize(lDirWs + i.viewDirWS);
					 half spe = max(dot(hDirWS, i.nDirWs),0.02f);
					 half4 specularColor = pow(spe,_Specular)*_SpecularColor;


					 half4 color = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv) * _BaseColor * i.color + specularColor;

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
