
using UnityEditor;
using UnityEngine;

public enum MyShaderTypeEnum
{
    GGX,
    Aniso,
    Cloth,
    SSS,
    CleraCoat,
    Volumetric
}

public class MyShaderEditor : ShaderGUI
{
    //2 value
    private MaterialEditor materialEditor;//当前材质面板
    private MaterialProperty[] materialProperties;//当前Shader的properties
    private Material targetMat;//绘制对象材质球
    private string[] targetKeyWords;//当前Shader keywords

    private  bool ModeDisplayed = false;
    private bool ClipDisplayed = false;
    private  bool ModeEnable = false;
    //初始面板状态
    private MyShaderTypeEnum myShaderTypeEnum = MyShaderTypeEnum.GGX;
    
    private MaterialProperty surface = null;
    private MaterialProperty zWriteMode = null;
    private MaterialProperty cullMode = null;
    private MaterialProperty zTestMode = null;
    private MaterialProperty srcBlend = null;
    private MaterialProperty dstBlend = null;
    private MaterialProperty blendMode = null;
    private MaterialProperty baseMap = null;
    private MaterialProperty baseColor = null;
    private MaterialProperty blinkColor = null;
    private MaterialProperty aoStrength = null;
    private MaterialProperty emissionInt = null;
    private MaterialProperty emission = null;
    private MaterialProperty normal = null;
    private MaterialProperty receive_shadows_off = null;
    private MaterialProperty normalSize = null;
    private MaterialProperty metallicGlossMap = null;
    private MaterialProperty smoothness = null;
    private MaterialProperty metallic = null;
    private MaterialProperty aniso_switch = null;
    private MaterialProperty aniso = null;
    private MaterialProperty clip_switch = null;
    private MaterialProperty cutoff = null;
    private MaterialProperty clothSwitch = null;
    private MaterialProperty Cloth = null;
    private MaterialProperty enableSGSSS = null;
    private MaterialProperty scatterAmt = null;
    private MaterialProperty clearcoatSwtich = null;
    private MaterialProperty clearCoat = null;
    private MaterialProperty clearCoatColor = null;
    private MaterialProperty clearCoatPower = null;
    private MaterialProperty clearCoatSmoothness = null;
    private MaterialProperty volumetricSwitch = null;
    private MaterialProperty volumeColor = null;
    private MaterialProperty envMap = null;
    private MaterialProperty refracRoughness = null;
    private MaterialProperty refraction = null;
    private MaterialProperty layerHeightBias = null;
    private MaterialProperty layer0Tint = null;
    private MaterialProperty layer0Tex = null;
    private MaterialProperty layer0SpeedX = null;
    private MaterialProperty layer0SpeedY = null;
    private MaterialProperty marbleColor = null;
    private MaterialProperty marbleTex = null;
    private MaterialProperty marbleHeightScale = null;
    
    
    private static class Styles
    {
        
        public static  GUIContent surface = EditorGUIUtility.TrTextContent("Surface", "Surface");
        public static  GUIContent zWriteMode = EditorGUIUtility.TrTextContent("深度写入", "ZWriteMode");
        public static  GUIContent cullMode = EditorGUIUtility.TrTextContent("剔除模式", "CullMode");
        public static  GUIContent zTestMode = EditorGUIUtility.TrTextContent("深度测试模式", "ZTestMode");
        public static  GUIContent srcBlend = EditorGUIUtility.TrTextContent("SrcBlend", "SrcBlend");
        public static  GUIContent dstBlend = EditorGUIUtility.TrTextContent("DstBlend", "DstBlend");
        public static  GUIContent blendMode =EditorGUIUtility.TrTextContent("混合模式选择", "tooltip");
        public static  GUIContent baseMap=EditorGUIUtility.TrTextContent("漫反射贴图(RGB) AO/Alpha(A)", "用来控制物体材质表面的漫反射颜色，A通道在不透明时为AO通道，透明时为透明度通道");
        public static  GUIContent baseColor=EditorGUIUtility.TrTextContent("漫反射颜色", "该颜色值直接*漫反射贴图");
        public static  GUIContent blinkColor = EditorGUIUtility.TrTextContent("漫反射颜色叠色", " 与baseColor 相乘 控制 blink");
        public static  GUIContent aoStrength=EditorGUIUtility.TrTextContent("AO强度", "tooltip");
        public static  GUIContent emissionInt=EditorGUIUtility.TrTextContent("自发光强度", "tooltip");
        public static  GUIContent emission=EditorGUIUtility.TrTextContent("自发光颜色", "tooltip");
        public static  GUIContent normal=EditorGUIUtility.TrTextContent("Normal 开关", "tooltip");
        public static  GUIContent receive_shadows_off=EditorGUIUtility.TrTextContent("是否接受阴影", "tooltip");
        public static  GUIContent normalSize=EditorGUIUtility.TrTextContent("法线贴图强度", "tooltip");
        public static  GUIContent metallicGlossMap=EditorGUIUtility.TrTextContent("法线贴图(RG) 金属都(B) 光滑度(A)", "tooltip");
        public static  GUIContent smoothness=EditorGUIUtility.TrTextContent("光滑度", "tooltip");
        public static  GUIContent metallic=EditorGUIUtility.TrTextContent("金属都", "tooltip");
        public static  GUIContent aniso_switch=EditorGUIUtility.TrTextContent("各向异性开关", "tooltip");
        public static  GUIContent aniso=EditorGUIUtility.TrTextContent("各向异性强度", "tooltip");
        public static  GUIContent clip_switch=EditorGUIUtility.TrTextContent("像素裁剪开关", "tooltip");
        public static  GUIContent cutoff=EditorGUIUtility.TrTextContent("像素材质值=>和Alpha有关", "tooltip");
        public static  GUIContent clothSwitch=EditorGUIUtility.TrTextContent("布料材质开关", "tooltip");
        public static GUIContent cloth = EditorGUIUtility.TrTextContent("布料参数调整", "tooltip");
        public static  GUIContent enableSGSSS=EditorGUIUtility.TrTextContent("高斯球谐SSS开关", "tooltip");
        public static  GUIContent scatterAmt=EditorGUIUtility.TrTextContent("高斯球谐参数", "tooltip");
        public static  GUIContent clearcoatSwtich=EditorGUIUtility.TrTextContent("薄膜半透材质开关", "tooltip");
        public static  GUIContent clearCoat=EditorGUIUtility.TrTextContent("薄膜半透强度", "tooltip");
        public static  GUIContent clearCoatColor=EditorGUIUtility.TrTextContent("薄膜半透颜色", "tooltip");
        public static  GUIContent clearCoatPower=EditorGUIUtility.TrTextContent("薄膜半透通透度", "tooltip");
        public static  GUIContent clearCoatSmoothness=EditorGUIUtility.TrTextContent("薄膜半透光滑度", "tooltip");
        public static  GUIContent volumetricSwitch=EditorGUIUtility.TrTextContent("体积材质开关", "tooltip");
        public static  GUIContent volumeColor=EditorGUIUtility.TrTextContent("体积材质整体颜色", "tooltip");
        public static  GUIContent envMap=EditorGUIUtility.TrTextContent("环境球贴图", "tooltip");
        public static  GUIContent refracRoughness=EditorGUIUtility.TrTextContent("折射粗糙度", "tooltip");
        public static  GUIContent refraction=EditorGUIUtility.TrTextContent("折射强度", "tooltip");
        public static  GUIContent layerHeightBias=EditorGUIUtility.TrTextContent("流动贴图强度", "tooltip");
        public static  GUIContent layer0Tint=EditorGUIUtility.TrTextContent("流动贴图颜色", "tooltip");
        public static  GUIContent layer0Tex=EditorGUIUtility.TrTextContent("流动贴图", "tooltip");
        public static  GUIContent layer0SpeedX=EditorGUIUtility.TrTextContent("流动贴图U方向流动速度", "tooltip");
        public static  GUIContent layer0SpeedY=EditorGUIUtility.TrTextContent("流动贴图V方向流动速度", "tooltip");
        public static  GUIContent marbleColor=EditorGUIUtility.TrTextContent("体积扰动贴图颜色", "tooltip");
        public static  GUIContent marbleTex=EditorGUIUtility.TrTextContent("体积扰动贴图", "tooltip");
        public static  GUIContent marbleHeightScale=EditorGUIUtility.TrTextContent("体积扰动贴图强度", "tooltip");

    }

    public void FindProperties(MaterialProperty[] prop )
    {
        
    surface = FindProperty("_Surface",prop);
    zWriteMode = FindProperty("_ZWriteMode",prop);
    cullMode = FindProperty("_CullMode",prop);
    zTestMode = FindProperty("_ZTestMode",prop);
    srcBlend = FindProperty("_SrcBlend",prop);
    dstBlend = FindProperty("_DstBlend",prop);
    //blendMode = FindProperty("_Mode",prop);
    baseMap = FindProperty("_BaseMap",prop);
    baseColor = FindProperty("_BaseColor", prop);
    blinkColor = FindProperty("_BlinkBaseColor", prop);
    aoStrength = FindProperty("_AOStrength", prop);
    emissionInt = FindProperty("_EmissionInt", prop);
    emission = FindProperty("_Emission",prop);
    normal= FindProperty("_NORMALMAP",prop);
    receive_shadows_off= FindProperty("_RECEIVE_SHADOWS_OFF",prop);
    normalSize= FindProperty("_NormalSize",prop);
    metallicGlossMap= FindProperty("_MetallicGlossMap",prop);
    smoothness= FindProperty("_Smoothness",prop);
    metallic= FindProperty("_Metallic",prop);
    aniso_switch= FindProperty("_ANISO_SWITCH",prop);
    aniso= FindProperty("_Aniso",prop);
    clip_switch= FindProperty("_CLIP_SWITCH",prop);
    cutoff= FindProperty("_Cutoff",prop); 
    clothSwitch= FindProperty("_ClothSwitch",prop);
    Cloth = FindProperty("_Cloth",prop);
    enableSGSSS= FindProperty("_EnableSGSSS",prop);
    scatterAmt= FindProperty("_ScatterAmt",prop);
    clearcoatSwtich= FindProperty("_ClearCoatSwitch",prop);
    clearCoat= FindProperty("_ClearCoat",prop);
    clearCoatColor = FindProperty("_ClearCoatColor", prop);
    clearCoatPower = FindProperty("_ClearCoatPower", prop);
    clearCoatSmoothness= FindProperty("_ClearCoatSmoothness",prop);
    volumetricSwitch= FindProperty("_VolumetricSwitch",prop);
    volumeColor= FindProperty("_VolumeColor",prop);
    envMap= FindProperty("_EnvMap",prop);
    refracRoughness= FindProperty("_RefracRoughness",prop);
    refraction= FindProperty("_Refraction",prop);
    layerHeightBias= FindProperty("_LayerHeightBias",prop);
    layer0Tint= FindProperty("_Layer0Tint",prop);
    layer0Tex= FindProperty("_Layer0Tex",prop);
    layer0SpeedX= FindProperty("_Layer0SpeedX",prop);
    layer0SpeedY= FindProperty("_Layer0SpeedY",prop);
    marbleColor= FindProperty("_MarbleColor",prop);
    marbleTex= FindProperty("_MarbleTex",prop);
    marbleHeightScale= FindProperty("_MarbleHeightScale",prop);
    }

    void checkToggleGroup(int i)
    {
        for (int s =0;s<toggleArray.Length;s++) {
            if (s != i)
            {
                toggleArray[s] = false;
            }
            else
            {
                toggleArray[s] = true;
            }
        }
    }

    void CheckKeyWord(Material material,int s)
    {
        for (int i=0;i<keyWords.Length;i++) {
            if (i==s)
            {
                material.EnableKeyword(keyWords[i]);
            }
            else
            {
                material.DisableKeyword(keyWords[i]);
            }
        }
    }

    //button sytel
    private GUIStyle style;
    //mode style
    private GUIStyle modeStyle; 
    private bool styleRed = false;

    public override void OnGUI(MaterialEditor materialEditor,MaterialProperty[] properties)
    {
        this.materialEditor = materialEditor;
        this.materialProperties = properties;
        this.targetMat = materialEditor.target as Material;
        this.targetKeyWords = targetMat.shaderKeywords;
        //init prop
        FindProperties(properties);
        //skin
        style = new GUIStyle(GUI.skin.button);
        modeStyle = new GUIStyle();
        modeStyle.normal.background = Texture2D.grayTexture;
        
        GUILayout.Label("Fun Formula Shader System");
        //base.OnGUI(materialEditor, properties);
        //关键字是否存在可以判断是否开启分支
        show();
        
    }

    private bool toggleGroup = false;
    public string vname = "name your variant here";
    bool[] toggleArray = new bool[6];
    private string[] types = new[] {"GGX", "Aniso", "Cloth", "SSS", "ClearCoat", "Volumetric"}; 
    private int ToggleIndex = 0;
    private string[] keyWords = new[] {"_GGX_SWITCH","_ANISO_SWITCH","_CLOTHSWITCH","_ENABLESGSSS","_CLEARCOATSWITCH","_VOLUMETRICSWITCH"};
    void show()
    {
        EditorGUIUtility.labelWidth = 0f;
//Draw ToolBox
        DrawToolBox();

        InitMaterial(materialEditor,targetMat);
        GUILayout.BeginHorizontal();
        //Primary properties
        for (int i=0;i<toggleArray.Length;i++) {
            if (toggleArray[i] = GUILayout.Toggle(toggleArray[i],types[i],style))
            {
                myShaderTypeEnum = (MyShaderTypeEnum)i;
                checkToggleGroup(i);
            }
        }
        GUILayout.EndHorizontal();
//Draw Standard        
        DrawStandard(materialEditor,targetMat);
        switch (myShaderTypeEnum)
        {
            case (MyShaderTypeEnum)0://GGX
                CheckKeyWord(targetMat,0);
                DrawGGX();
                break;
            case (MyShaderTypeEnum)1://Aniso
                CheckKeyWord(targetMat,1);
                DrawAniso(materialEditor,targetMat);
                break;
            case (MyShaderTypeEnum)2://Cloth
                CheckKeyWord(targetMat,2);
                DrawCloth(materialEditor,targetMat);
                break;
            case (MyShaderTypeEnum)3://SSS
                CheckKeyWord(targetMat,3);
                DrawSSS(materialEditor,targetMat);
                break;
            case (MyShaderTypeEnum)4://ClearCoat
                CheckKeyWord(targetMat,4);
                DrawCleraCoat(materialEditor,targetMat);
                break;
            case (MyShaderTypeEnum)5://Volumetric
                CheckKeyWord(targetMat,5);
                DrawVolumetric(materialEditor,targetMat);
                break;
            default:
                break;
        }

//function-------------------------------------------------------------------
        
        void DrawStandard(MaterialEditor m_materialEditor, Material m_material)
        {
            GUILayout.Space(20);
            if (Header(Styles.blendMode,ref ModeDisplayed))
            {
                GUILayout.BeginHorizontal();
                if (GUILayout.Button("不透明设置"))
                {
                    m_material.SetFloat("_Surface",0);
                    m_material.SetFloat("_ZWriteMode",1);
                    m_material.SetFloat("_CullMode",2);
                    m_material.SetFloat("_SrcBlend",1);
                    m_material.SetFloat("_DstBlend",0);
                    m_material.renderQueue = 2000;
                }

                if (GUILayout.Button("半透明设置"))
                {
                    m_material.SetFloat("_Surface",1);
                    m_material.SetFloat("_ZWriteMode",0);
                    m_material.SetFloat("_CullMode",2);
                    m_material.SetFloat("_SrcBlend",5);
                    m_material.SetFloat("_DstBlend",10);
                    m_material.renderQueue = 3000;
                }

                GUILayout.EndHorizontal();
                m_materialEditor.ShaderProperty(surface,Styles.surface);
                m_materialEditor.ShaderProperty(zWriteMode,Styles.zWriteMode);
                m_materialEditor.ShaderProperty(cullMode,Styles.cullMode);
                m_materialEditor.ShaderProperty(zTestMode,Styles.zTestMode);
                m_materialEditor.ShaderProperty(srcBlend,Styles.srcBlend);
                m_materialEditor.ShaderProperty(dstBlend,Styles.dstBlend);
            }

            if (Header(Styles.clip_switch,ref ClipDisplayed))
            {
                m_materialEditor.ShaderProperty(clip_switch,Styles.clip_switch);
                m_materialEditor.ShaderProperty(cutoff,Styles.cutoff);
            }

            if (m_material.HasProperty("_BaseMap"))
            {

                GUILayout.BeginVertical(GUI.skin.box);
                m_materialEditor.TexturePropertySingleLine(Styles.baseMap,baseMap,baseColor, blinkColor);
                m_materialEditor.TextureScaleOffsetProperty(baseMap);
                GUILayout.EndVertical();
                GUILayout.BeginVertical(GUI.skin.box);
                m_materialEditor.TexturePropertySingleLine(Styles.metallicGlossMap,metallicGlossMap,normalSize);
                m_materialEditor.TextureScaleOffsetProperty(metallicGlossMap);
                m_materialEditor.ShaderProperty(metallic,Styles.metallic);
                m_materialEditor.ShaderProperty(smoothness,Styles.smoothness);
                GUILayout.EndVertical();
                GUILayout.BeginVertical(GUI.skin.box);
                m_materialEditor.ShaderProperty( emission, Styles.emission);
                m_materialEditor.ShaderProperty(emissionInt,Styles.emissionInt);
                m_materialEditor.ShaderProperty(aoStrength,Styles.aoStrength);
                m_materialEditor.ShaderProperty(receive_shadows_off,Styles.receive_shadows_off);
                GUILayout.EndVertical();

                // GUILayout.BeginVertical(GUI.skin.box);
                // GUILayout.Label("裁剪模块");
                //
                // GUILayout.EndVertical();
            }
        }

//draw GGX
        void DrawGGX()
        {
            
        }
//draw Aniso
        void DrawAniso(MaterialEditor materialEditor,Material material)
        {
            if (material.HasProperty("_Aniso"))
            {
                GUILayout.BeginVertical(modeStyle);
                materialEditor.ShaderProperty(aniso,Styles.aniso);
                GUILayout.EndHorizontal();
            }
        }
//draw Cloth
        void DrawCloth(MaterialEditor materialEditor,Material material)
        {
            if (material.HasProperty("_Cloth"))
            {
                GUILayout.BeginVertical(modeStyle);
                materialEditor.ShaderProperty(Cloth,Styles.cloth);
                GUILayout.EndVertical();
            }
        }
//draw SSS
        void DrawSSS(MaterialEditor materialEditor,Material material)
        {
            if (material.HasProperty("_ScatterAmt"))
            {
                GUILayout.BeginVertical(modeStyle);
                materialEditor.ShaderProperty(scatterAmt,Styles.scatterAmt);
                GUILayout.EndVertical();
            }
        }
//draw ClearCoat
        void DrawCleraCoat(MaterialEditor materialEditor,Material material)
        {
            if (material.HasProperty("_ClearCoat"))
            {
                GUILayout.BeginVertical(modeStyle);
                materialEditor.ShaderProperty(clearCoatColor,Styles.clearCoatColor);
                materialEditor.ShaderProperty(clearCoatPower,Styles.clearCoatPower);
                materialEditor.ShaderProperty(clearCoat,Styles.clearCoat);
                materialEditor.ShaderProperty(clearCoatSmoothness,Styles.clearCoatSmoothness);
                GUILayout.EndVertical();
            }
        }
//draw Volumetric
        void DrawVolumetric(MaterialEditor materialEditor,Material material)
        {
            if (material.HasProperty("_VolumeColor"))
            {
                GUILayout.BeginVertical(modeStyle);
                materialEditor.ShaderProperty(volumeColor,Styles.volumeColor);
                materialEditor.TexturePropertySingleLine(Styles.envMap,envMap);
                materialEditor.ShaderProperty(refraction,Styles.refraction);
                materialEditor.ShaderProperty(refracRoughness,Styles.refracRoughness);
                materialEditor.ShaderProperty(layerHeightBias,Styles.layerHeightBias);
                materialEditor.ShaderProperty(layer0Tint,Styles.layer0Tint);
                materialEditor.TexturePropertySingleLine(Styles.layer0Tex,layer0Tex);
                materialEditor.ShaderProperty(layer0SpeedX,Styles.layer0SpeedX);
                materialEditor.ShaderProperty(layer0SpeedY,Styles.layer0SpeedY);
                materialEditor.ShaderProperty(marbleColor,Styles.marbleColor);
                materialEditor.TexturePropertySingleLine(Styles.marbleTex,marbleTex);
                materialEditor.ShaderProperty(marbleHeightScale,Styles.marbleHeightScale);
                
                GUILayout.EndVertical();
            }
        }
//Draw Tool box
        void DrawToolBox()
        {
            GUILayout.BeginHorizontal(GUI.skin.box);
            if (GUILayout.Button("PBR 数值参考工具",GUILayout.Height(30)))
            {
                // PBRReference.openShaderRef();
                System.Diagnostics.Process.Start("explorer.exe",
                    "https://funf.yuque.com/docs/share/781da3bb-44aa-4c9d-b128-b3e134da1eaf?# 《PBR 各类材质和真实相机参数参考》");
                Debug.Log("打开模板");
            }
            if (GUILayout.Button("TempTool",GUILayout.Height(30)))
            {
                PBRReference.openShaderRef();
                Debug.Log("打开模板");
            }

            GUILayout.EndHorizontal();
        }


//Init Material
        void InitMaterial(MaterialEditor materialEditor,Material material)
        {
            for (int i=0;i<targetKeyWords.Length;i++) {
                for (int s=0;s<keyWords.Length;s++) {
                    if (keyWords[s]==targetKeyWords[i])
                    {
                        checkToggleGroup(s);
                    }
                }
            }
        }

    }
    
    #region Header element
    // FROM: Unity Standard Assets - Cinematic Effects - EditorGUIHelper
    private static class HeaderStyles
    {
        public static GUIStyle header = "ShurikenModuleTitle";
        public static GUIStyle headerCheckbox = "ShurikenCheckMark";

        static HeaderStyles()
        {
            header.font = (new GUIStyle("Label")).font;
            header.border = new RectOffset(15, 7, 4, 4);
            header.fixedHeight = 22;
            header.contentOffset = new Vector2(20f, -2f);
        }
    }

    /// <summary>
    /// Draw a togleable group header with checkbox to enable.
    /// </summary>
    /// <param name="title">Header title.</param>
    /// <param name="isDisplayed">Is group displayed.</param>
    /// <param name="isEnabled">Is group enabled.</param>
    public static bool Header(GUIContent title, ref bool isDisplayed, ref bool isEnabled)
    {
        Rect headerRect = GUILayoutUtility.GetRect(16f, 22f, HeaderStyles.header);
        GUI.Box(headerRect, title, HeaderStyles.header);

        Rect toggleRect = new Rect(headerRect.x + 4f, headerRect.y + 4f, 13f, 13f);
        if (Event.current.type == EventType.Repaint)
            HeaderStyles.headerCheckbox.Draw(toggleRect, false, false, isEnabled, false);

        Event e = Event.current;
        if (e.type == EventType.MouseDown)
        {
            if (toggleRect.Contains(e.mousePosition))
            {
                isEnabled = !isEnabled;
                e.Use();
            }
            else if (headerRect.Contains(e.mousePosition))
            {
                isDisplayed = !isDisplayed;
                e.Use();
            }
        }

        return isDisplayed;
    }
    
    public static bool Header(GUIContent title, ref bool isDisplayed)
    {
        Rect headerRect = GUILayoutUtility.GetRect(16f, 22f, HeaderStyles.header);
        GUI.Box(headerRect, title, HeaderStyles.header);

        Rect toggleRect = new Rect(headerRect.x + 4f, headerRect.y + 4f, 13f, 13f);
        Event e = Event.current;
        if (e.type == EventType.MouseDown)
        {
            if (toggleRect.Contains(e.mousePosition))
            {
                // isEnabled = !isEnabled;
                e.Use();
            }
            else if (headerRect.Contains(e.mousePosition))
            {
                isDisplayed = !isDisplayed;
                e.Use();
            }
        }

        return isDisplayed;
    }
    #endregion
    
    
}
