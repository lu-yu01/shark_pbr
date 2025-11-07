#ifndef UNIVERSAL_MYSSS_INCLUDED
#define UNIVERSAL_MYSSS_INCLUDED

#define UNITY_PI 3.1415926f
struct SG
{
     float3 Ampitude;
     float3 Axis;
     float Sharpness;
};
float3 EvaluateSG(in SG sg,in float3 dir)
{
     float cosAngle = dot(dir,sg.Axis);
     return sg.Ampitude*exp(sg.Sharpness*(cosAngle-1.0f));
}

float3 ApproximateSGIntegral(in SG sg)
{
     return 2*UNITY_PI*(sg.Ampitude/sg.Sharpness);
}
            
SG MakeNormalizedSG(float3 LightDir,half Sharpness,half3 LightInTensity)
    {

        SG sg;
        sg.Axis = LightDir;
        sg.Sharpness = Sharpness;
        sg.Ampitude = 1.0f;
        sg.Ampitude = rcp(ApproximateSGIntegral(sg));
        return sg;
    }
            
float3 SGIrradianceFitted(in SG lightingLobe, in float3 normal)
{
        const float muDotN = dot(lightingLobe.Axis, normal);
        const float lambda = lightingLobe.Sharpness;

        const float c0 = 0.36f;
        const float c1 = 1.0f / (4.0f * c0);

        float eml  = exp(-lambda);
        float em2l = eml * eml;
        float rl   = rcp(lambda);

        float scale = 1.0f + 2.0f * em2l - rl;
        float bias  = (eml - em2l) * rl - em2l;

        float x  = sqrt(1.0f - scale);
        float x0 = c0 * muDotN;
        float x1 = c1 * x;

        float n = x0 + x1;

        float y = (abs(x0) <= x1) ? n * n / x : saturate(muDotN);

        float normalizedIrradiance = scale * y + bias;

        return normalizedIrradiance * ApproximateSGIntegral(lightingLobe);
}

float3 CreateSphereGaussians(float3 L,float3 ScatterAmt,float3 N,float LightIntensity)
{
    float3 diffuse = float3(1,1,1);
    SG redKernel = MakeNormalizedSG(L,1.0f/max(ScatterAmt.x,0.0001f),LightIntensity);
    SG greenKernel = MakeNormalizedSG(L,1.0f/max(ScatterAmt.y,0.0001f),LightIntensity);
    SG blueKernel = MakeNormalizedSG(L,1.0f/max(ScatterAmt.z,0.0001f),LightIntensity);

    diffuse = float3(SGIrradianceFitted(redKernel,N).x,
                    SGIrradianceFitted(greenKernel,N).x,
                    SGIrradianceFitted(blueKernel,N).x
    );
    return diffuse;
}

#endif
