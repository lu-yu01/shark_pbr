#ifndef UNIVERSAL_MYVOLUMETRIC_INCLUDED
#define UNIVERSAL_MYVOLUMETRIC_INCLUDED
#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
float3 GetCamPosTexcoord(float4 Tangent,float3 normal,float3 position )
{
    float3 tangent = Tangent.xyz;
    float3 bnormal = cross(tangent,normal);
    float3x3 tbn_t = float3x3(tangent,bnormal,normal);
    float3 camPosLocal = mul(unity_WorldToObject,float4(_WorldSpaceCameraPos,1.0f)).xyz;
    float3 dirToCamLocal = camPosLocal - position;
    float3 camPosTexcoord = mul(tbn_t,dirToCamLocal);
    return camPosTexcoord;
}





#endif
