// Shader created with Shader Forge v1.38 
// Shader Forge (c) Freya Holmer - http://www.acegikmo.com/shaderforge/
// Note: Manually altering this data may prevent you from opening it in Shader Forge

Shader "EZ/Particles/guangzhu_H" {
    Properties {
        _MainTex ("MainTex", 2D) = "white" {}
        [HDR]_TintColor ("Color", Color) = (0.5,0.5,0.5,1)
        _UVSpeed ("sudu", float ) = 1
        _MaskTex ("zhezhao1", 2D) = "white" {}
        _Dissolve_Speed ("sudu_copy", float) = 2
        _DissolveTex ("zhezhao2", 2D) = "white" {}
        _DissolveVal ("rongjielv", Range(0, 50)) = 1
		[Enum(UnityEngine.Rendering.CullMode)]_CullMode("CullMode", float) = 0 
		[Enum(Off, 0, On, 1)]_ZWriteMode("ZWriteMode", float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)]_ZTestMode("ZTestMode", Float) = 4
		[Enum(UnityEngine.Rendering.BlendMode)] _MSrcBlend("SrcBlend", Float) = 5
		[Enum(UnityEngine.Rendering.BlendMode)] _MDstBlend("DstBlend", Float) = 10
		_MinX("Min X", Float) = -100000
		_MaxX("Max X", Float) = 100000
		_MinY("Min Y", Float) = -100000
		_MaxY("Max Y", Float) = 100000
    }
    SubShader {
		Tags{"RenderType" = "Transparent" "Queue" = "Transparent" "IgnoreProjector" = "True" "PreviewType" = "Plane" "PerformanceChecks" = "False" "RenderPipeline" = "UniversalPipeline"}
        Pass {
            Tags {
                "LightMode"="UniversalForward"
            }
			BlendOp[_BlendOp]
			Blend[_MSrcBlend][_MDstBlend]
			ZWrite[_ZWriteMode]
			ZTest[_ZTestMode]
			Cull[_CullMode]
			HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
			#pragma multi_compile _ _NIGHT_MODE
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl" 

			TEXTURE2D(_MainTex);
			SAMPLER(sampler_MainTex);
			TEXTURE2D(_MaskTex);
			SAMPLER(sampler_MaskTex);
			TEXTURE2D(_DissolveTex);
			SAMPLER(sampler_DissolveTex);

			CBUFFER_START(UnityPerMaterial)

			half4 _MainTex_ST;
			half4 _MaskTex_ST;
			half4 _DissolveTex_ST;
            half4 _TintColor;
            half _UVSpeed;
            half _Dissolve_Speed;
            half _DissolveVal;
			float _MinX;
			float _MaxX;
			float _MinY;
			float _MaxY;
			CBUFFER_END
			half4 _CharaPosition;
			half4 _ShadowColor;
			float _ShadowMaxDistance;
            struct VertexInput {
                half4 vertex : POSITION;
                half4 vertexColor : COLOR;
                half2 texcoord0 : TEXCOORD0;
            };
            struct VertexOutput {
                half4 pos : SV_POSITION;
                half4 vertexColor : COLOR;
                half2 uv0 : TEXCOORD0;
				float3 vpos : TEXCOORD1;
            	float3 worldPos:TEXCOORD2;
            };
            VertexOutput vert (VertexInput v) {
                VertexOutput o = (VertexOutput)0;
                o.uv0 = v.texcoord0;
                o.vertexColor = v.vertexColor;
				o.vpos = v.vertex.xyz;
                o.pos = TransformObjectToHClip( v.vertex.xyz );
            	o.worldPos = mul(unity_ObjectToWorld,v.vertex).xyz;
                return o;
            }
            half4 frag(VertexOutput i) : COLOR 
			{
                half2 maskuv = (i.uv0 + (_Time.g * _Dissolve_Speed) * half2(-1,0));

				half4 _MaskTex_var = SAMPLE_TEXTURE2D(_MaskTex, sampler_MaskTex, TRANSFORM_TEX(maskuv, _MaskTex));

				half4 _DissolveTex_var = SAMPLE_TEXTURE2D(_DissolveTex, sampler_DissolveTex, TRANSFORM_TEX(i.uv0, _DissolveTex));

                clip((_MaskTex_var.r*_DissolveTex_var.r*_DissolveVal) - 0.5);

                half2 node_8809 = (i.uv0+(_Time.g*_UVSpeed)*half2(-1,0));

				half4 _MainTex_var = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, TRANSFORM_TEX(node_8809,_MainTex));

				
                half3 emissive = (_MainTex_var.rgb*i.vertexColor.rgb*pow(_TintColor.rgb,2.2)*2.0);
                half3 finalColor = emissive;
				half4 finalRGBA = half4(finalColor,(_MainTex_var.a*i.vertexColor.a*_TintColor.a));

			#ifdef _NIGHT_MODE
				float4 charaPos = _CharaPosition;
				float3 worldPos = i.worldPos.xyz;
				float dis = 1-pow(saturate(distance(charaPos.xyz,worldPos)/_ShadowMaxDistance),charaPos.a);
				float3 shadowColor = lerp(1,_ShadowColor.rgb,1-dis);
				finalRGBA.rgb =finalRGBA.rgb*shadowColor;
			#endif


				float newAlpha = 1;
				newAlpha *= (i.vpos.x >= _MinX);
				newAlpha *= (i.vpos.x <= _MaxX);
				newAlpha *= (i.vpos.y >= _MinY);
				newAlpha *= (i.vpos.y <= _MaxY);
				finalRGBA.rgba *= newAlpha;
                return finalRGBA;
            }
				ENDHLSL
        }
    }
}
