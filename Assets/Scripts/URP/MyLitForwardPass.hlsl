#ifndef UNIVERSAL_MYFORWARD_LIT_PASS_INCLUDED
#define UNIVERSAL_MYFORWARD_LIT_PASS_INCLUDED

#include "MyLighting.hlsl"
#include "MyVolumetric.hlsl"
struct Attributes
{
	float4 positionOS   : POSITION;
	float3 normalOS     : NORMAL;
	float4 tangentOS    : TANGENT;
	float2 texcoord     : TEXCOORD0;
	float2 lightmapUV   : TEXCOORD1;
	half4 color		:	COLOR0;
	UNITY_VERTEX_INPUT_INSTANCE_ID
};
struct Varyings
{
	float2 uv                       : TEXCOORD0;
	DECLARE_LIGHTMAP_OR_SH(lightmapUV, vertexSH, 1);

//#if defined(REQUIRES_WORLD_SPACE_POS_INTERPOLATOR)
	float3 positionWS               : TEXCOORD2;
//#endif

	float3 normalWS                 : TEXCOORD3;
#ifdef _NORMALMAP
	float4 tangentWS                : TEXCOORD4;    // xyz: tangent, w: sign
#endif
	float3 viewDirWS                : TEXCOORD5;

	half4 fogFactorAndVertexLight   : TEXCOORD6; // x: fogFactor, yzw: vertex light

	half4 color                     :COLOR;
#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
	float4 shadowCoord              : TEXCOORD7;
#endif
#if _VOLUMETRICSWITCH
	float3 camPosTexcoord           :TEXCOORD8;
#endif	
	float4 positionCS               : SV_POSITION;
	UNITY_VERTEX_INPUT_INSTANCE_ID
		UNITY_VERTEX_OUTPUT_STEREO
};

///////////////////////////////////////////////////////////////////////////////
//                  Vertex and Fragment functions                            //
///////////////////////////////////////////////////////////////////////////////

// Used in Standard (Physically Based) shader
Varyings LitPassVertex(Attributes input)
{
	Varyings output = (Varyings)0;

	UNITY_SETUP_INSTANCE_ID(input);
	UNITY_TRANSFER_INSTANCE_ID(input, output);
	UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

	VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
#if _VOLUMETRICSWITCH
	output.camPosTexcoord = GetCamPosTexcoord(input.tangentOS,input.normalOS,input.positionOS.xyz);
#endif
	
	// normalWS and tangentWS already normalize.
	// this is required to avoid skewing the direction during interpolation
	// also required for per-vertex lighting and SH evaluation
#ifdef _NORMALMAP
	VertexNormalInputs normalInput = GetVertexNormalInputs(input.normalOS, input.tangentOS);
#else
    VertexNormalInputs normalInput = GetVertexNormalInputs(input.normalOS);
#endif
	float3 viewDirWS = GetCameraPositionWS() - vertexInput.positionWS;
	half3 vertexLight = VertexLighting(vertexInput.positionWS, normalInput.normalWS);
	half fogFactor = ComputeFogFactor(vertexInput.positionCS.z);
 
	output.uv = TRANSFORM_TEX(input.texcoord, _BaseMap);

	// already normalized from normal transform to WS.
	output.normalWS = normalInput.normalWS;
	output.viewDirWS = viewDirWS;
#ifdef _NORMALMAP
	real sign = input.tangentOS.w * GetOddNegativeScale();
	output.tangentWS = half4(normalInput.tangentWS.xyz, sign);
#endif

	OUTPUT_LIGHTMAP_UV(input.lightmapUV, unity_LightmapST, output.lightmapUV);
	//OUTPUT_SH(output.normalWS.xyz, output.vertexSH);

	output.fogFactorAndVertexLight = half4(fogFactor, vertexLight);

//#if defined(REQUIRES_WORLD_SPACE_POS_INTERPOLATOR)
	output.positionWS = vertexInput.positionWS;
//#endif

#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
	output.shadowCoord = GetShadowCoord(vertexInput);
#endif

	output.positionCS = vertexInput.positionCS;
	output.color=input.color;
	return output;
} 

void MyInitializeInputData(Varyings input, half3 normalTS, out InputData inputData ,out half3 tangent,out half3 bnormal) //normalTS 切线空间的法线
{
	inputData = (InputData)0;
	tangent = (half3)0;
	bnormal = (half3)0;
//#if defined(REQUIRES_WORLD_SPACE_POS_INTERPOLATOR)
	inputData.positionWS = input.positionWS;
//#endif

	half3 viewDirWS = SafeNormalize(input.viewDirWS); // 防止 viewDirWS （0,0,0）
	// 切线空间法线计算
#ifdef _NORMALMAP
	float sgn = input.tangentWS.w;      // should be either +1 or -1
	float3 bitangent = sgn * cross(input.normalWS.xyz, input.tangentWS.xyz);
	tangent = input.tangentWS.xyz;
	bnormal = bitangent.xyz;
	inputData.normalWS = TransformTangentToWorld(normalTS, half3x3(input.tangentWS.xyz, bitangent.xyz, input.normalWS.xyz));
#else
    inputData.normalWS = input.normalWS;
#endif
    
	inputData.viewDirectionWS = viewDirWS; // 视线 worldSpace

    //inputData.normalWS *= dot(viewDirWS, inputData.normalWS) > 0 ? 1 : -1;
    
    // 法线归一化
    inputData.normalWS = NormalizeNormalPerPixel(inputData.normalWS);
    
// shadowcoord 根据 世界坐标 动态 计算 shadowmap 的uv值
#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
	inputData.shadowCoord = input.shadowCoord;
//#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
//	inputData.shadowCoord = TransformWorldToShadowCoord(inputData.positionWS);//positionWS worldSpace
//#else
//	inputData.shadowCoord = float4(0, 0, 0, 0);
#endif
	//// 雾
	inputData.fogCoord = input.fogFactorAndVertexLight.x;
	////雾的计算再说
    inputData.vertexLighting = input.fogFactorAndVertexLight.yzw;
	// 环境光 需要lightmap 法线 关键函数
	inputData.bakedGI = SAMPLE_GI(input.lightmapUV, input.vertexSH, inputData.normalWS);
    // 省一个 lightmapui
    //inputData.bakedGI = SAMPLE_GI(input.uv, input.vertexSH, inputData.normalWS);
}

// Used in Standard (Physically Based) shader
half4 LitPassFragment(Varyings input) : SV_Target
{
	UNITY_SETUP_INSTANCE_ID(input);
	UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

	MySurfaceData surfaceData;
	MyInitializeStandardLitSurfaceData(input.uv, surfaceData);

	InputData inputData;
	half3 bnormal;
	half3 tangent;
	MyInitializeInputData(input, surfaceData.normalTS, inputData,tangent,bnormal);
	half3 normalNoMap = normalize(input.normalWS);

	half4 color = MyUniversalFragmentPBR(inputData, surfaceData.albedo, surfaceData.metallic, surfaceData.specular, surfaceData.smoothness,
		surfaceData.occlusion,_Aniso,_Cloth,_ClearCoat,_ClearCoatColor,_ClearCoatPower,_ClearCoatSmoothness,tangent,bnormal,normalNoMap);

	color  = color * lerp(1, surfaceData.occlusion*input.color.r, _AOStrength);
	color.rgb = _Emission.rgb*_EmissionInt+color.rgb;
//Volumetric

#ifdef _VOLUMETRICSWITCH
	float3 V = normalize(input.viewDirWS);
	float3 N = normalize(input.normalWS);
	float3 R = refract(-V,N,1/_Refraction);
	float3 eyeVec = normalize(input.camPosTexcoord);
	float height = SAMPLE_TEXTURE2D(_MarbleTex,sampler_MarbleTex,input.uv*_MarbleTex_ST.xy+_MarbleTex_ST.zw).r;
	float v = height*_MarbleHeightScale -(_MarbleHeightScale*0.5);
	float2 newCoords = input.uv+eyeVec.xy*v;
	half4 texMarble = SAMPLE_TEXTURE2D(_MarbleTex,sampler_MarbleTex,newCoords*_MarbleTex_ST.xy+_MarbleTex_ST.zw)*_MarbleColor;

	float3 colorLayerAccum = float3(0.0,0.0,0.0);
	float layerDepthFalloffAccum = 1.0;
	float LayerHeightBiaseAccum = _LayerHeightBias;
	float2 layerBaseUV = input.uv * _Layer0Tex_ST.xy+_Layer0Tex_ST.zw+_Time.x*float2(_Layer0SpeedX,_Layer0SpeedY);
	float2 layerParallaxUV = layerBaseUV+eyeVec.xy*v+eyeVec.xy*-LayerHeightBiaseAccum;
	colorLayerAccum += SAMPLE_TEXTURE2D(_Layer0Tex,sampler_Layer0Tex,layerParallaxUV).xyz*layerDepthFalloffAccum*_Layer0Tint.xyz;

	
	float4 env = SAMPLE_TEXTURECUBE_LOD(_EnvMap,sampler_EnvMap,R,_RefracRoughness*7);
	float4 indirectSpecular = color;
	
	color.rgb = texMarble.xyz*_VolumeColor.rgb
				+colorLayerAccum*_VolumeColor.rgb
				+env.xyz
				+indirectSpecular.rgb
	;
#endif
#ifdef _NIGHT_MODE
	float4 charaPos = _CharaPosition;
	float3 worldPos = inputData.positionWS.xyz;
	float dis = 1-pow(saturate(distance(charaPos.xyz,worldPos)/_ShadowMaxDistance),charaPos.a);
	float3 shadowColor = lerp(1,_ShadowColor.rgb,1-dis);
	color.rgb =color.rgb*shadowColor;
#endif


//end Volumetric
	color.rgb = MixFog(color.rgb, inputData.fogCoord);
    color.a = OutputAlpha(surfaceData.occlusion, _Surface) * _BaseColor.a;
#if _CLIP_SWITCH
	clip(surfaceData.occlusion.r-_Cutoff);
#endif
	
	return color;
}

#endif
