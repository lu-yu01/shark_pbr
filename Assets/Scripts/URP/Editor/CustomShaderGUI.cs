using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;

public class CustomShaderGUI : ShaderGUI
{
    /// <summary>
    /// 为了完成我们的工作，我们需要访问三样东西，我们将它们存储在字段中
    /// 首先是材质编辑​​器，它是负责显示和编辑材质的底层编辑器对象。其次是对正在编辑的材料的引用，
    /// 我们可以通过targets编辑器的属性进行检索。
    /// 它被定义为一个Object数组，因为它targets是通用Editor类的一个属性。第三个是可以编辑的属性数组。
    /// </summary>
    MaterialEditor editor;
    Object[] materials;
    MaterialProperty[] properties;

    bool HasProperty(string name) =>
    FindProperty(name, properties, false) != null;

    RenderQueue RenderQueue
    {
        set
        {
            foreach (Material m in materials)
            {
                m.renderQueue = (int)value;
            }
        }
    }
    public override void OnGUI(
        MaterialEditor materialEditor, MaterialProperty[] properties)
    {
        EditorGUI.BeginChangeCheck();
        base.OnGUI(materialEditor, properties);
        editor = materialEditor;
        materials = materialEditor.targets;
        this.properties = properties;

        if (EditorGUI.EndChangeCheck())
        {
            if (HasProperty("_Surface"))
            {
                foreach (Material material in materials)
                {

                    float surfaceType = material.GetFloat("_Surface");
                    if (surfaceType == 0)
                    {
                        material.renderQueue = (int)RenderQueue.Geometry;
                        material.SetOverrideTag("RenderType", "Opaque");
                    }
                    else
                    {
                        material.renderQueue = (int)RenderQueue.Transparent;
                        material.SetOverrideTag("RenderType", "Transparent");
                    }
                    material.renderQueue += material.HasProperty("_QueueOffset") ? (int)material.GetFloat("_QueueOffset") : 0;
                }
            }
        }
    }
    //然后调整关键字版本，SetProperty以便仅在相关属性存在时才设置关键字。
    void SetProperty(string name, string keyword, bool value)
    {
        if (SetProperty(name, value ? 1f : 0f))
        {
            SetKeyword(keyword, value);
        }
    }
    bool SetProperty(string name, float value)
    {
        MaterialProperty property = FindProperty(name, properties, false);
        if (property != null)
        {
            property.floatValue = value;
            return true;
        }
        return false;
    }
    void SetKeyword(string keyword, bool enabled)
    {
        if (enabled)
        {
            foreach (Material m in materials)
            {
                m.EnableKeyword(keyword);
            }
        }
        else
        {
            foreach (Material m in materials)
            {
                m.DisableKeyword(keyword);
            }
        }
    }
}