// Shader created with Shader Forge v1.38 
// Shader Forge (c) Neat Corporation / Joachim Holmer - http://www.acegikmo.com/shaderforge/
// Note: Manually altering this data may prevent you from opening it in Shader Forge
/*SF_DATA;ver:1.38;sub:START;pass:START;ps:flbk:,iptp:0,cusa:False,bamd:0,cgin:,lico:0,lgpr:1,limd:1,spmd:1,trmd:0,grmd:0,uamb:True,mssp:True,bkdf:False,hqlp:False,rprd:False,enco:False,rmgx:True,imps:True,rpth:0,vtps:0,hqsc:True,nrmq:1,nrsp:0,vomd:0,spxs:False,tesm:0,olmd:1,culm:0,bsrc:3,bdst:7,dpts:2,wrdp:False,dith:0,atcv:False,rfrpo:True,rfrpn:Refraction,coma:15,ufog:False,aust:True,igpj:True,qofs:0,qpre:3,rntp:2,fgom:False,fgoc:True,fgod:False,fgor:False,fgmd:0,fgcr:0.5,fgcg:0.5,fgcb:0.5,fgca:1,fgde:0.01,fgrn:0,fgrf:300,stcl:False,atwp:False,stva:128,stmr:255,stmw:255,stcp:6,stps:0,stfa:0,stfz:0,ofsf:0,ofsu:0,f2p0:False,fnsp:True,fnfb:False,fsmp:False;n:type:ShaderForge.SFN_Final,id:4795,x:33264,y:32946,varname:node_4795,prsc:2|emission-2393-OUT,alpha-488-OUT;n:type:ShaderForge.SFN_Tex2d,id:6074,x:31801,y:32800,ptovrint:False,ptlb:wenli,ptin:_MainTex,varname:_MainTex,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,ntxv:2,isnm:False|UVIN-3588-OUT;n:type:ShaderForge.SFN_Multiply,id:2393,x:32095,y:32907,varname:node_2393,prsc:2|A-6074-RGB,B-797-RGB,C-9695-RGB;n:type:ShaderForge.SFN_Color,id:797,x:31801,y:32989,ptovrint:True,ptlb:Color,ptin:_TintColor,varname:_TintColor,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,c1:0.5,c2:0.5,c3:0.5,c4:1;n:type:ShaderForge.SFN_VertexColor,id:9695,x:31801,y:33204,varname:node_9695,prsc:2;n:type:ShaderForge.SFN_Multiply,id:488,x:32268,y:33157,varname:node_488,prsc:2|A-797-A,B-9695-A,C-6074-A,D-1803-A;n:type:ShaderForge.SFN_TexCoord,id:6086,x:30229,y:32793,varname:node_6086,prsc:2,uv:0,uaff:False;n:type:ShaderForge.SFN_Tex2d,id:8188,x:30639,y:32793,ptovrint:False,ptlb:_Niuqu,ptin:_Niuqu,varname:_Niuqu,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,ntxv:0,isnm:False|UVIN-4624-UVOUT;n:type:ShaderForge.SFN_TexCoord,id:6698,x:30979,y:32601,varname:node_6698,prsc:2,uv:0,uaff:False;n:type:ShaderForge.SFN_Add,id:4198,x:30998,y:32793,varname:node_4198,prsc:2|A-6698-UVOUT,B-7899-OUT;n:type:ShaderForge.SFN_Panner,id:4624,x:30414,y:32793,varname:node_4624,prsc:2,spu:-0.2,spv:0|UVIN-6086-UVOUT,DIST-8193-OUT;n:type:ShaderForge.SFN_Multiply,id:7899,x:30822,y:32793,varname:node_7899,prsc:2|A-1933-OUT,B-8188-G;n:type:ShaderForge.SFN_Slider,id:1933,x:30620,y:32649,ptovrint:False,ptlb:_Niuqufudu,ptin:_Niuqufudu,varname:_Niuqufudu,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,min:0,cur:0,max:1;n:type:ShaderForge.SFN_TexCoord,id:6930,x:31252,y:32521,varname:node_6930,prsc:2,uv:0,uaff:False;n:type:ShaderForge.SFN_Panner,id:4313,x:31437,y:32521,varname:node_4313,prsc:2,spu:-1,spv:0|UVIN-6930-UVOUT;n:type:ShaderForge.SFN_Add,id:3588,x:31599,y:32777,varname:node_3588,prsc:2|A-5791-OUT,B-4198-OUT;n:type:ShaderForge.SFN_Slider,id:5976,x:31437,y:32398,ptovrint:False,ptlb:wenlisudu,ptin:_MainTexsudu,varname:_MainTexsudu,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,min:0,cur:0,max:1;n:type:ShaderForge.SFN_Multiply,id:5791,x:31619,y:32521,varname:node_5791,prsc:2|A-5976-OUT,B-4313-UVOUT;n:type:ShaderForge.SFN_Time,id:1611,x:30205,y:32563,varname:node_1611,prsc:2;n:type:ShaderForge.SFN_Multiply,id:8193,x:30414,y:32589,varname:node_8193,prsc:2|A-1611-T,B-9889-OUT;n:type:ShaderForge.SFN_ValueProperty,id:9889,x:30205,y:32716,ptovrint:False,ptlb:_Niuqusudu,ptin:_Niuqusudu,varname:_Niuqusudu,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,v1:0;n:type:ShaderForge.SFN_Tex2d,id:1803,x:31827,y:33387,ptovrint:False,ptlb:zhezhao,ptin:_Mask,varname:_Mask,prsc:2,glob:False,taghide:False,taghdr:False,tagprd:False,tagnsco:False,tagnrm:False,ntxv:3,isnm:False;proporder:6074-797-8188-1933-5976-9889-1803;pass:END;sub:END;*/

Shader "EZ/Particles/NiuQu"{
    Properties {
        _MainTex ("wenli", 2D) = "black" {}
        _Mask ("zhezhao", 2D) = "bump" {}
        _Niuqu ("_Niuqu", 2D) = "white" {}
        [HDR]_TintColor ("Color", Color) = (0.5,0.5,0.5,1)
		[Enum(UnityEngine.Rendering.BlendMode)] _MSrcBlend("SrcBlend", Float) = 5
		[Enum(UnityEngine.Rendering.BlendMode)] _MDstBlend("DstBlend", Float) = 10
		[Enum(Off, 0, On, 1)]_ZWriteMode("ZWriteMode", float) = 0
		[Enum(UnityEngine.Rendering.CullMode)]_CullMode("CullMode", float) = 0
		[Enum(UnityEngine.Rendering.CompareFunction)]_ZTestMode("ZTestMode", Float) = 4
        _Niuqufudu ("_Niuqufudu", Range(0, 1)) = 0
        _MainTexsudu ("wenlisudu", Range(0, 1)) = 0
        _Niuqusudu ("_Niuqusudu", Float ) = 0
		_MinX("Min X", Float) = -100000
		_MaxX("Max X", Float) = 100000
		_MinY("Min Y", Float) = -100000
		_MaxY("Max Y", Float) = 100000
    }
    SubShader {
			Tags{"RenderType" = "Transparent" "Queue" = "Transparent" "IgnoreProjector" = "True" "PreviewType" = "Plane" "PerformanceChecks" = "False" "RenderPipeline" = "UniversalPipeline"}
			ColorMask RGB

			Blend[_MSrcBlend][_MDstBlend]
			ZWrite[_ZWriteMode]
			ZTest[_ZTestMode]
			Cull[_CullMode]
			Lighting Off
		Pass {
			Tags { "LightMode" = "UniversalForward" }
			HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
			#pragma multi_compile _ _NIGHT_MODE
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
				TEXTURE2D(_MainTex);
				SAMPLER(sampler_MainTex);

				TEXTURE2D(_Mask);
				SAMPLER(sampler_Mask);

				TEXTURE2D(_Niuqu);
				SAMPLER(sampler_Niuqu);

				CBUFFER_START(UnityPerMaterial)
				float4 _MainTex_ST;
				float4 _Mask_ST;
				float4 _Niuqu_ST;
				float4 _TintColor;
				float _Niuqufudu;
				float _MainTexsudu;
				float _Niuqusudu;

				float _MinX;
				float _MaxX;
				float _MinY;
				float _MaxY;
				CBUFFER_END
				half4 _CharaPosition;
				half4 _ShadowColor;
				float _ShadowMaxDistance;

            struct VertexInput {
                float4 vertex : POSITION;
                float2 texcoord0 : TEXCOORD0;
                float4 vertexColor : COLOR;
            };
            struct VertexOutput {
                float4 pos : SV_POSITION;
                float2 uv0 : TEXCOORD0;
				float3 vpos : TEXCOORD1;
                float4 vertexColor : COLOR;
            	float3 worldPos:TEXCOORD2;
            };
            VertexOutput vert (VertexInput v) {
                VertexOutput o = (VertexOutput)0;
                o.uv0 = v.texcoord0;
                o.vertexColor = v.vertexColor;
				o.vpos = v.vertex.xyz;
                o.pos = TransformObjectToHClip( v.vertex.xyz );
            	o.worldPos = mul(UNITY_MATRIX_M,v.vertex).xyz;
                return o;
            }
            float4 frag(VertexOutput i) : COLOR {
                float4 node_1227 = _Time;
                float4 node_1611 = _Time;
                float2 node_4624 = (i.uv0+(node_1611.g*_Niuqusudu)*float2(-0.2,0));
                float4 _Niuqu_var = SAMPLE_TEXTURE2D(_Niuqu, sampler_Niuqu, TRANSFORM_TEX(node_4624, _Niuqu));
                float2 node_3588 = ((_MainTexsudu*(i.uv0+node_1227.g*float2(-1,0)))+(i.uv0+(_Niuqufudu*_Niuqu_var.g)));
                float4 _MainTex_var = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex,TRANSFORM_TEX(node_3588, _MainTex));
                float3 emissive = (_MainTex_var.rgb*pow(_TintColor.rgb,2.2)*i.vertexColor.rgb);
                float3 finalColor = emissive;
                float4 _Mask_var = SAMPLE_TEXTURE2D(_Mask,sampler_Mask,TRANSFORM_TEX(i.uv0, _Mask));
				float4 finalRGBA = float4(finalColor,(_TintColor.a*i.vertexColor.a*_MainTex_var.a*_Mask_var.a));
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
	CustomEditor "CustomShaderGUI"
}
