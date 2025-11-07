#ifndef UNIVERSAL_MYLIT_INPUT_INCLUDED
#define UNIVERSAL_MYLIT_INPUT_INCLUDED

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/CommonMaterial.hlsl"
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/SurfaceInput.hlsl"

CBUFFER_START(UnityPerMaterial)
    float4 _BaseMap_ST;
    float4 _MetallicGlossMap_ST;
    float4 _BaseColor;
    float4 _BlinkBaseColor;
    half _Smoothness;
    half _Metallic;
    half _Surface;
    half _AOStrength;
    half _NormalSize;
    half4 _Emission;
    half _EmissionInt;
    half _Aniso;
    half _Cloth;
    half3 _ScatterAmt;
    half4 _ClearCoatColor;
    half _ClearCoatPower;
    half _ClearCoat;
    half _ClearCoatSmoothness;
    //half _GIStrength; by:zihao.zhang
    //half _MyTest;  by:zihao.zhang
    half _Cutoff;
//Volumetric
    half4 _VolumeColor;
    half4 _MarbleTex_ST;
    half4 _Layer0Tex_ST;
    half _RefracRoughness;
    half _Refraction;
    half _LayerHeightBias;
    half4 _Layer0Tint;
    half _Layer0SpeedX;
    half _Layer0SpeedY;
    half4 _MarbleColor;
    half _MarbleHeightScale;

CBUFFER_END
#ifdef _VOLUMETRICSWITCH
    TEXTURECUBE(_EnvMap);SAMPLER(sampler_EnvMap);
    TEXTURE2D(_Layer0Tex);SAMPLER(sampler_Layer0Tex);
    TEXTURE2D(_MarbleTex);SAMPLER(sampler_MarbleTex);
#endif
half4 _CharaPosition;
half4 _ShadowColor;
float _ShadowMaxDistance;

#if defined(_NORMALMAP)
    TEXTURE2D(_MetallicGlossMap);   SAMPLER(sampler_MetallicGlossMap);
    #define SAMPLE_METALLICSPECULAR(uv) SAMPLE_TEXTURE2D(_MetallicGlossMap, sampler_MetallicGlossMap, uv)
#else
#define SAMPLE_METALLICSPECULAR(uv) float4(1,1,1,1)
#endif
inline void MyInitializeStandardLitSurfaceData(float2 uv, out MySurfaceData outSurfaceData)
{
    half4 albedoAlpha = SampleAlbedoAlpha(uv, TEXTURE2D_ARGS(_BaseMap, sampler_BaseMap)); // baseMap Rgb

    half4 specGloss = SAMPLE_METALLICSPECULAR(uv*_MetallicGlossMap_ST.xy+_MetallicGlossMap_ST.zw);
    outSurfaceData.albedo = albedoAlpha.rgb * _BaseColor.rgb * _BlinkBaseColor.rgb; // ��������ɫ 
#if _VOLUMETRICSWITCH
	outSurfaceData.albedo = half3(0,0,0);
#endif	
    outSurfaceData.metallic = specGloss.b * _Metallic; // ������ �� r
    outSurfaceData.specular = half3(0.0h, 0.0h, 0.0h); // �߹� �� 0 0 0 ��������ͳһ�ͼ����

    outSurfaceData.smoothness = specGloss.a * _Smoothness; // �⻬��
#if defined(_NORMALMAP)
	float3 normalTangent = specGloss.xyz;
	normalTangent.xy = specGloss.xy * 2 - 1;
    normalTangent *=_NormalSize;
	normalTangent.z = sqrt(1.0 - saturate(dot(normalTangent.xy, normalTangent.xy)));
    outSurfaceData.normalTS = normalTangent;
#else
    // unuse
    outSurfaceData.normalTS = outSurfaceData.specular;
#endif



    outSurfaceData.occlusion = albedoAlpha.a; // AO �������ڵ� һ�ῴ����ô��� �Ż��浽 baseMap ��a ����
	// ��Ҫ�ɵ�
	//outSurfaceData.emission = SampleEmission(uv, _EmissionColor.rgb, TEXTURE2D_ARGS(_EmissionMap, sampler_EmissionMap));// �Է��� ��� metallic �ò��Ͽ��Դ��ȥ
	// ��Ҫ�ɵ�
	//outSurfaceData.alpha = albedoAlpha.a; // ������͸����
}

#endif // UNIVERSAL_INPUT_SURFACE_PBR_INCLUDED
