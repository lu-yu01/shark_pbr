using System.Collections;
using System.Collections.Generic;
using UnityEditor;
using UnityEngine;

public class MyFXShaderEditor : ShaderGUI
{
    private MaterialEditor materialEditor;
    private MaterialProperty[] materialProperties;
    private Material targetMat;
    private string[] targetKeyWorld;


    private MaterialProperty mainTex;
    private MaterialProperty baseColor;
    private MaterialProperty parallaxMap;
    private MaterialProperty normalMap;
    private MaterialProperty height_scale;
    private MaterialProperty loop;
    private MaterialProperty fresnelPow;
    private MaterialProperty fresnelSize;
    private MaterialProperty ao;

    private  static class  Styles
    {
        public static GUIContent mainTex = EditorGUIUtility.TrTextContent("漫反射贴图(RGB)", "");
        public static GUIContent baseColor = EditorGUIUtility.TrTextContent("漫反射颜色", "");
        public static GUIContent parallaxMap = EditorGUIUtility.TrTextContent("视差贴图(深度贴图)", "");
        public static GUIContent normalMap = EditorGUIUtility.TrTextContent("法线贴图", "");
        public static GUIContent height_scale = EditorGUIUtility.TrTextContent("视差贴图强度值", "");
        public static GUIContent loop = EditorGUIUtility.TrTextContent("视差贴图循环次数", "");
        public static GUIContent fresnelPow = EditorGUIUtility.TrTextContent("AO范围值", "");
        public static GUIContent fresnelSize = EditorGUIUtility.TrTextContent("AO强度值", "");
        public static GUIContent ao = EditorGUIUtility.TrTextContent("AO强度(需要视差贴图)", "");
        
    }

    public void FindProperties(MaterialProperty[] prop)
    {
        mainTex = FindProperty("_MainTex", prop);
        baseColor = FindProperty("_BaseColor", prop);
        parallaxMap = FindProperty("_ParallaxMap", prop);
        normalMap = FindProperty("_NormalMap", prop);
        height_scale = FindProperty("height_scale", prop);
        loop = FindProperty("_Loop", prop);
        fresnelPow = FindProperty("_AOlPow", prop);
        fresnelSize = FindProperty("_AOlSize", prop);
        ao = FindProperty("_AO", prop);

    }

    public override void OnGUI(MaterialEditor materialEditor, MaterialProperty[] properties)
    {
        //base.OnGUI(materialEditor, properties);
        this.materialEditor = materialEditor;
        this.materialProperties = properties;
        this.targetMat = materialEditor.target as Material;
        this.targetKeyWorld = targetMat.shaderKeywords;
        
        FindProperties(properties);
        
        show();
    }

    private GUIStyle style;
    void show()
    {
        style = new GUIStyle();
        style.normal.textColor = Color.red;
        materialEditor.TexturePropertySingleLine(Styles.mainTex,mainTex,baseColor);
        materialEditor.TextureScaleOffsetProperty(mainTex);

        materialEditor.TexturePropertySingleLine(Styles.parallaxMap,parallaxMap);
        materialEditor.TextureScaleOffsetProperty(parallaxMap);
        materialEditor.TexturePropertySingleLine(Styles.normalMap,normalMap);
        materialEditor.TextureScaleOffsetProperty(normalMap);
        materialEditor.ShaderProperty(height_scale,Styles.height_scale);
        if (targetMat.HasProperty("_Loop"))
        {
            if (targetMat.GetFloat("_Loop")>8)
            {
                
                GUILayout.Label("请注意，过高的循环次数将导致性能消耗很高。",style);
            }
        }

        materialEditor.ShaderProperty(loop,Styles.loop);
        materialEditor.ShaderProperty(fresnelPow,Styles.fresnelPow);
        materialEditor.ShaderProperty(fresnelSize,Styles.fresnelSize);
        materialEditor.ShaderProperty(ao,Styles.ao);
        
    }
}
