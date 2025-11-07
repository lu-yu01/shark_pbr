Shader "Universal Render Pipeline/MyLit"
{
	Properties
	{

		[Enum(Opaque, 0, Transparent, 1)] _Surface("SurfaceType", Float) = 0.0

		[Enum(Off, 0, On, 1)]_ZWriteMode("ZWriteMode", float) = 1
		[Enum(UnityEngine.Rendering.CullMode)]_CullMode("CullMode", float) = 2
		[Enum(UnityEngine.Rendering.CompareFunction)]_ZTestMode("ZTestMode", Float) = 4
		
		[Enum(UnityEngine.Rendering.BlendMode)] _SrcBlend("SrcBlend", Float) = 1.0 
		[Enum(UnityEngine.Rendering.BlendMode)] _DstBlend("DstBlend", Float) = 0.0

		[MainTexture] _BaseMap("Albedo", 2D) = "white" {}
		 _BaseColor("Color", Color) = (1,1,1,1)
		_BlinkBaseColor("BlinkBaseColor", Color) = (1,1,1,1)
		_AOStrength("AoStrength", Range(0.0, 1.0)) = 1
		//_GIStrength("GIStrength", Range(0.0, 1.0)) = 0 by:zihao.zhang

		//_MyTest("_MyTest", Range(0.0, 1.0)) = 0 by:zihao.zhang
		_EmissionInt("EmissionIntensity",Range(0.0,3.0))=0
		_Emission("Emission",Color)=(1,1,1,1)

		
		
		[Toggle(_NORMALMAP)] _NORMALMAP ("NORMALMAP", Float) = 1 

		[Toggle(_RECEIVE_SHADOWS_OFF)] _RECEIVE_SHADOWS_OFF("OffReceiveShadows", Float) = 1 
		_NormalSize("NormalSize",Range(0,2))=1
		_MetallicGlossMap("Metallic", 2D) = "bump" {}
		_Smoothness("Smoothness _MetallicGlossMap.a", Range(0.0, 1.0)) = 0.5
		_Metallic("Metallic _MetallicGlossMap.b", Range(0.0, 1.0)) = 0.0
		[Toggle(_ANISO_SWITCH)]_ANISO_SWITCH("Aniso_Switch",int)=0
		_Aniso("Aniso",Range(0,1))=0
		[Toggle(_CLIP_SWITCH)] _CLIP_SWITCH("Clip_Off",Float)=0
		_Cutoff("Clip",Float)=0
		[Toggle(_GGX_SWITCH)]_GGX_SWITCH("GGX_SWITCH",int)=0
[Header(Cloth_____________________________________________________________)]
		[Toggle(_CLOTHSWITCH)]_ClothSwitch("clothSwitch",int)=0		
		_Cloth("Cloth",Range(0,1))=0
[Header(SSS_______________________________________________________________)]
		[Toggle(_ENABLESGSSS)]_EnableSGSSS("EnableSSS",int)=0
		_ScatterAmt("ScatterAmt",Vector)=(0,0,0,0)
[Header(ClearCoat__________________________________________________________)]
		[Toggle(_CLEARCOATSWITCH)]_ClearCoatSwitch("ClearCoat",int)=0
		_ClearCoatColor("ClearCoatColor",Color)=(1,1,1,1)
		_ClearCoatPower("ClearCoatPower",Float)=1
		_ClearCoat("ClearCoat",range(0,1))=0
		_ClearCoatSmoothness("ClearCoatSmoothness",Range(0,1))=1	
[Header(Volumetric_________________________________________________________)]
		
		[Toggle(_VOLUMETRICSWITCH)]_VolumetricSwitch("VolumetricSwitch",int)=0	
		_VolumeColor("VolumeColor",Color)=(1,1,1,1)
		_EnvMap("EnvMap",Cube)="white"{}
		_RefracRoughness("RefractionRoughness",Range(0,1))=1
		_Refraction("Refraction",Range(1,2))=1
		
		_LayerHeightBias("LayerHeightBias",Float)=1
		_Layer0Tint("Layer0Tint",Color)=(1,1,1,1)
		_Layer0Tex("Layer0Tex",2D)="black"{}
		_Layer0SpeedX("Layer0SpeedX",Float)=1
		_Layer0SpeedY("Layer0SpeedY",Float)=1
		
		_MarbleColor("MarbleColor",Color)=(1,1,1,1)
		_MarbleTex("MarbleTex",2D)="white"{}
		_MarbleHeightScale("MarbleHeightScale",Range(0,3.5))=0.1
		
		//_CharaPosition("_CharaPosition",Vector)=(0,0,0,0)
	} 

		SubShader
		{
			// Universal Pipeline tag is required. If Universal render pipeline is not set in the graphics settings
			// this Subshader will fail. One can add a subshader below or fallback to Standard built-in to make this
			// material work with both Universal Render Pipeline and Builtin Unity Pipeline
			Tags{"RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" "IgnoreProjector" = "True"}
			LOD 300

			// ------------------------------------------------------------------
			//  Forward pass. Shades all light in a single pass. GI + emission + Fog
			Pass
			{ 
			Name "MyForwardLit"
			Tags{"LightMode" = "UniversalForward"}

			Blend[_SrcBlend][_DstBlend]
			ZWrite[_ZWriteMode]
			ZTest[_ZTestMode]
			Cull[_CullMode]
			HLSLPROGRAM

			#include "MyLitInput.hlsl"
			#include "MyLitForwardPass.hlsl"

			// Material Keywords 有可能有用

			#pragma multi_compile _ _ADDITIONAL_LIGHTS // 多盏灯
			#pragma multi_compile _ _ADDITIONAL_LIGHT_SHADOWS // 多盏灯阴影

			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS // 接受阴影

			#pragma shader_feature _RECEIVE_SHADOWS_OFF

			#pragma shader_feature_local _GGX_SWITCH
			#pragma shader_feature_local _CLIP_SWITCH   //clip 开关
			#pragma shader_feature_local  _ANISO_SWITCH	//Aniso 开关
			#pragma shader_feature_local  _ENABLESGSSS	// 球谐高斯开关
			#pragma shader_feature_local  _CLEARCOATSWITCH	//ClearCoat 开关
			#pragma shader_feature_local  _CLOTHSWITCH	//Cloth开关
			#pragma shader_feature_local  _VOLUMETRICSWITCH   //Volumetric 开关
			#pragma multi_compile _ _NIGHT_MODE
			//#pragma multi_compile _ _SHADOWS_SOFT // 控制接受阴影的是否是软阴影 地面一层的阴影 用一下ok的
			//#pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE // 级联shadwo


			// -------------------------------------
			// Unity defined keywords
			#pragma shader_feature _NORMALMAP
			// In directional mode Enlighten bakes dominant light direction
		    #pragma multi_compile _ DIRLIGHTMAP_COMBINED // 带 法线的 lightmap 
			#pragma multi_compile _ LIGHTMAP_ON
			
			//--------------------------------------
			// GPU Instancing
			#pragma multi_compile_instancing // srpbatcher 优先 回打断 instancing
			#pragma multi_compile_fog

			#pragma vertex LitPassVertex
			#pragma fragment LitPassFragment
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
			#include "Packages/com.unity.render-pipelines.universal/Shaders/LitInput.hlsl"
			#include "MyShadowCasterPass.hlsl"

			#pragma multi_compile_instancing
			#pragma vertex ShadowPassVertex
			#pragma fragment ShadowPassFragment
			ENDHLSL
		}

		Pass
		{
			Name "DepthOnly"
			Tags{"LightMode" = "DepthOnly"}

			ZWrite On
			ColorMask 0
			Cull[_Cull]

			HLSLPROGRAM
			// Required to compile gles 2.0 with standard srp library
			#pragma prefer_hlslcc gles
			#pragma exclude_renderers d3d11_9x
			#pragma target 2.0

			#pragma vertex DepthOnlyVertex
			#pragma fragment DepthOnlyFragment

			// -------------------------------------
			// Material Keywords
			#pragma shader_feature _ALPHATEST_ON
			#pragma shader_feature _SMOOTHNESS_TEXTURE_ALBEDO_CHANNEL_A

			//--------------------------------------
			// GPU Instancing
			#pragma multi_compile_instancing

			#include "Packages/com.unity.render-pipelines.universal/Shaders/LitInput.hlsl"
			#include "MyDepthOnlyPass.hlsl"
			ENDHLSL
		}
			Pass
			{
				Name "Meta"
				Tags{"LightMode" = "Meta"}

				Cull Off

				HLSLPROGRAM
				// Required to compile gles 2.0 with standard srp library
				#pragma prefer_hlslcc gles
				#pragma exclude_renderers d3d11_9x

				#pragma vertex UniversalVertexMeta
				#pragma fragment UniversalFragmentMeta

				#pragma shader_feature _SPECULAR_SETUP
				#pragma shader_feature _EMISSION
				#pragma shader_feature _METALLICSPECGLOSSMAP
				#pragma shader_feature _ALPHATEST_ON
				#pragma shader_feature _ _SMOOTHNESS_TEXTURE_ALBEDO_CHANNEL_A

				#pragma shader_feature _SPECGLOSSMAP

				#include "MyLitInput.hlsl"
				#include "MyLitMetaPass.hlsl"

				ENDHLSL
			}
		}
		//CustomEditor "CustomShaderGUI"
	CustomEditor "MyShaderEditor"

}
