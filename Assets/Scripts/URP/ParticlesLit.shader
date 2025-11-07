// Unity built-in shader source. Copyright (c) 2016 Unity Technologies. MIT license (see license.txt)
Shader "EZ/Particles/Lit"
{
	Properties
	{
		[Enum(Opaque, 0, Transparent, 1)] _Surfaceaa("SurfaceType", Float) = 1.0
		[MainColor] [HDR]_BaseColor("BaseColor", Color) = (1,1,1,1)
		_BlinkBaseColor("BlinkBaseColor", Color) = (1,1,1,1)
		[MainTexture] _MainTex("Particle Texture", 2D) = "white" {}
		[Enum(UnityEngine.Rendering.BlendOp)]  _BlendOp("BlendOp", Float) = 0
		[Enum(UnityEngine.Rendering.BlendMode)] _MSrcBlend("SrcBlend", Float) = 5
		[Enum(UnityEngine.Rendering.BlendMode)] _MDstBlend("DstBlend", Float) = 10
		[Enum(Off, 0, On, 1)]_ZWriteMode("ZWriteMode", float) = 0
		[Enum(UnityEngine.Rendering.CullMode)]_CullMode("CullMode", float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)]_ZTestMode("ZTestMode", Float) = 4
		_MinX("Min X", Float) = -100000
		_MaxX("Max X", Float) = 100000
		_MinY("Min Y", Float) = -100000
		_MaxY("Max Y", Float) = 100000
		[Toggle(_DISALPHA)]_DisAlpha("DisAlpha",int)=0
		_DisAlphaAtten("DisAlphaAtten",Float)=100
		_minDis("MinDis",Float)=100
		[Toggle(_ALPHATOADD)]_AlphaToAdd("AlphaToAdd",int)=0
	}

		// Universal Render Pipeline subshader. If URP is installed this will be used.
			SubShader
		{
			Tags{"RenderType" = "Transparent" "Queue" = "Transparent" "IgnoreProjector" = "True" "PreviewType" = "Plane" "PerformanceChecks" = "False" "RenderPipeline" = "UniversalPipeline"}
			ColorMask RGB

			BlendOp[_BlendOp]
			Blend[_MSrcBlend][_MDstBlend]
			ZWrite[_ZWriteMode]
			ZTest[_ZTestMode]
			Cull[_CullMode]

			Lighting Off
			Pass
			{
				Tags { "LightMode" = "UniversalForward" }

				HLSLPROGRAM
				#pragma vertex vert
				#pragma fragment frag
                #pragma shader_feature_local _DISALPHA
				#pragma shader_feature_local _ALPHATOADD
				#pragma multi_compile _ _NIGHT_MODE
				#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

				struct Attributes
				{
					float4 positionOS   : POSITION;
					float2 uv           : TEXCOORD0;
					float4 color           : COLOR;
				};

				struct Varyings
				{
					float4 color           : COLOR;
					float4 positionHCS  : SV_POSITION;
					float2 uv           : TEXCOORD0;
					float3 worldPos:TEXCOORD2;
					float3 vpos : TEXCOORD1;
				};

				TEXTURE2D(_MainTex);
				SAMPLER(sampler_MainTex);

				CBUFFER_START(UnityPerMaterial)
				float4 _MainTex_ST;
				half4 _BaseColor;
				half4 _BlinkBaseColor;
				float _MinX;
				float _MaxX;
				float _MinY;
				float _MaxY;
				float _DisAlphaAtten;
				float _minDis;
				CBUFFER_END
				half4 _CharaPosition;
				half4 _ShadowColor;
				float _ShadowMaxDistance;
				Varyings vert(Attributes IN)
				{
					Varyings OUT;
					OUT.vpos = IN.positionOS.xyz;
					OUT.positionHCS = TransformObjectToHClip(IN.positionOS.xyz);
					OUT.uv = TRANSFORM_TEX(IN.uv, _MainTex);
					OUT.color = IN.color;
					OUT.worldPos = mul(UNITY_MATRIX_M,IN.positionOS).xyz;
					return OUT;
				}

				half4 frag(Varyings IN) : SV_Target
				{
#if _DISALPHA
                    float3 worldPos = IN.worldPos;
                    float3 camPos = _WorldSpaceCameraPos.xyz-worldPos;
                    float dis = saturate((length(camPos)-_minDis)/_DisAlphaAtten);
					IN.color =IN.color*dis;

#endif		
					half4 finalRGBA = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, IN.uv) * _BaseColor * IN.color;


				#ifdef _NIGHT_MODE
					float4 charaPos = _CharaPosition;
					float3 worldPos_shadow = IN.worldPos.xyz;
					float dis_shadow = 1-pow(saturate(distance(charaPos.xyz,worldPos_shadow)/_ShadowMaxDistance),charaPos.a);
					float3 shadowColor = lerp(1,_ShadowColor.rgb,1-dis_shadow);
					finalRGBA.rgb =finalRGBA.rgb*shadowColor;
				#endif
					
					float newAlpha = 1;
					newAlpha *= (IN.vpos.x >= _MinX);
					newAlpha *= (IN.vpos.x <= _MaxX);
					newAlpha *= (IN.vpos.y >= _MinY);
					newAlpha *= (IN.vpos.y <= _MaxY);
					finalRGBA.rgba *= newAlpha;
#if _ALPHATOADD
					finalRGBA.rgb *= finalRGBA.a;
#endif
				
					return pow(finalRGBA,2.2);

				}
				ENDHLSL
			}
		}
			CustomEditor "CustomShaderGUI"
}


