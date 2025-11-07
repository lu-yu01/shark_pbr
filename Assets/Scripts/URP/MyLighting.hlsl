#ifndef UNIVERSAL_MYLIGHTING_INCLUDED
#define UNIVERSAL_MYLIGHTING_INCLUDED

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
#include "MyBRDF.hlsl"

inline void MyInitializeBRDFData(half3 albedo, half metallic, half3 specular, half smoothness, out MyBRDFData outBRDFData)
{
#ifdef _SPECULAR_SETUP
	half reflectivity = ReflectivitySpecular(specular);
	half oneMinusReflectivity = 1.0 - reflectivity;

	outBRDFData.diffuse = albedo * (half3(1.0h, 1.0h, 1.0h) - specular);
	outBRDFData.specular = specular;
#else

    half oneMinusReflectivity = OneMinusReflectivityMetallic(metallic);
    half reflectivity = 1.0 - oneMinusReflectivity;

    outBRDFData.diffuse = albedo * oneMinusReflectivity;
    outBRDFData.specular = lerp(kDieletricSpec.rgb, albedo, metallic);
#endif
    
    outBRDFData.grazingTerm = saturate(smoothness + reflectivity);
    outBRDFData.perceptualRoughness = PerceptualSmoothnessToPerceptualRoughness(smoothness);
    outBRDFData.roughness = max(PerceptualRoughnessToRoughness(outBRDFData.perceptualRoughness), HALF_MIN);
    outBRDFData.roughness2 = outBRDFData.roughness * outBRDFData.roughness;

    outBRDFData.normalizationTerm = outBRDFData.roughness * 4.0h + 2.0h;
    outBRDFData.roughness2MinusOne = outBRDFData.roughness2 - 1.0h;
}

half3 MyEnvironmentBRDF(MyBRDFData brdfData, half3 indirectDiffuse, half3 indirectSpecular, half fresnelTerm)
{
    half3 c = indirectDiffuse * brdfData.diffuse;
    float surfaceReduction = 1.0 / (brdfData.roughness2 + 1.0);
    c += surfaceReduction * indirectSpecular * lerp(brdfData.specular, brdfData.grazingTerm, fresnelTerm);
    return c;
}
half3 MyGlobalIllumination(MyBRDFData brdfData, half3 bakedGI, half occlusion, half3 normalWS, half3 viewDirectionWS)
{
    half3 reflectVector = reflect(-viewDirectionWS, normalWS);
    half fresnelTerm = Pow4(1.0 - saturate(dot(normalWS, viewDirectionWS)));
    occlusion = 1;
    half3 indirectDiffuse = bakedGI * occlusion;
    half3 indirectSpecular = GlossyEnvironmentReflection(reflectVector, brdfData.perceptualRoughness, occlusion);

    return MyEnvironmentBRDF(brdfData, indirectDiffuse, indirectSpecular, fresnelTerm);
}

half3 MyLightingPhysicallyBased2(BRDFData brdfData, half3 lightColor, half3 lightDirectionWS, half lightAttenuation, half3 normalWS, half3 viewDirectionWS)
{
    half NdotL = saturate(dot(normalWS, lightDirectionWS));
    half3 radiance = lightColor * (lightAttenuation * NdotL);
    return radiance;
}

half3 MYLightingPhysicallyBased(BRDFData brdfData, Light light, half3 normalWS, half3 viewDirectionWS)
{
    return MyLightingPhysicallyBased2(brdfData, light.color, light.direction, light.distanceAttenuation * light.shadowAttenuation, normalWS, viewDirectionWS);
}

half4 MyUniversalFragmentPBR(InputData inputData, half3 albedo, half metallic, half3 specular,
		half smoothness, half occlusion,half Aniso,half Cloth,half clearCoat,half4 clearCoatColor,half clearCoatPower,half clearCoatSmoothness,half3 tangent,half3 bnormal,half3 normalNoMap)
{
    MyBRDFData brdfData;
    MyBRDFData brdfData2;
    MyInitializeBRDFData(albedo, metallic, specular, smoothness, brdfData);
    
    Light mainLight = GetMainLight(inputData.shadowCoord);
    MixRealtimeAndBakedGI(mainLight, inputData.normalWS, inputData.bakedGI, half4(0, 0, 0, 0));
    half3 color = MyGlobalIllumination(brdfData, inputData.bakedGI, occlusion, inputData.normalWS, inputData.viewDirectionWS);
    //return float4(inputData.bakedGI.rgb,1);
#if _CLEARCOATSWITCH
   
    half3 L = normalize(mainLight.direction);
    half3 N = normalize(inputData.normalWS);
    half3 V = normalize(inputData.viewDirectionWS);
    half3 H = normalize(L+V);
    half3 R = reflect(-V,N);
    half NoL = saturate(dot(N,L));
    half NoH = saturate(dot(N,H));
    half NoV = 1-saturate(dot(N,V));
    half VoH = dot(V,H);
    half powNoV = pow(NoV,clearCoatPower);
    half F0 = 0.04;
    half Fc = pow(1-VoH,5);
    half F = Fc +(1-Fc)*F0;

    half LayerAttenuation = 1-F;
    LayerAttenuation *= LayerAttenuation;
    
    half4 encodedIrradiance = SAMPLE_TEXTURECUBE_LOD(unity_SpecCube0, samplerunity_SpecCube0, R, (1-clearCoatSmoothness)*7);
    half3 irradiance =lerp(DecodeHDREnvironment(encodedIrradiance, unity_SpecCube0_HDR),clearCoatColor.rgb,clearCoatColor.a);
    color = lerp(color,irradiance*LayerAttenuation*powNoV,clearCoat);
    
#endif



	// brdfData ���� MyBRDFData BRDFData
    half3 pbrColor = float3(0,0,0);
#if _GGX_SWITCH
    pbrColor = My_LightingPhysicallyBased(brdfData, mainLight, inputData.normalWS, inputData.viewDirectionWS);
#endif
#if _ANISO_SWITCH    
    pbrColor = My_LightingPhysicallyAniso(brdfData,Aniso,tangent,bnormal, mainLight, inputData.normalWS, inputData.viewDirectionWS);

#endif
#if _CLOTHSWITCH
    pbrColor  = My_LightingPhysicallyCloth(brdfData,Aniso,Cloth,tangent,bnormal, mainLight, inputData.normalWS, inputData.viewDirectionWS);

#endif
#if _ENABLESGSSS
    pbrColor = My_LightingPhysicallySSS(brdfData, mainLight, inputData.normalWS, inputData.viewDirectionWS,_ScatterAmt);
#endif
#if _CLEARCOATSWITCH
    pbrColor =  My_LightingPhysicallyClearCoat(brdfData, mainLight, inputData.normalWS,normalNoMap,inputData.viewDirectionWS,clearCoat,clearCoatSmoothness);
#endif    

    #ifdef LIGHTMAP_ON
        //pbrColor = pbrColor * lerp(half3(1,1,1),inputData.bakedGI,_GIStrength);
        pbrColor = pbrColor * lerp(half3(1,1,1),inputData.bakedGI,1);//by:zihao.zhang
    #endif

    color += pbrColor;

    half3 oriColor = half3(0, 0, 0);
#ifdef _ADDITIONAL_LIGHTS
    uint pixelLightCount = GetAdditionalLightsCount();
    for (uint lightIndex = 0u; lightIndex < pixelLightCount; ++lightIndex)
    {
        Light light = GetAdditionalLight(lightIndex, inputData.positionWS);
        oriColor += MYLightingPhysicallyBased(brdfData, light, inputData.normalWS, inputData.viewDirectionWS);
    }
#endif

#ifdef _ADDITIONAL_LIGHTS_VERTEX
    oriColor += inputData.vertexLighting * brdfData.diffuse;
#endif
    return half4(color + oriColor * color * mainLight.shadowAttenuation / _MainLightColor.a, 1);
}
#endif
