using Sirenix.OdinInspector;
using Sirenix.OdinInspector.Editor;
using Sirenix.Utilities;
using Sirenix.Utilities.Editor;
using UnityEditor;
using UnityEngine;

public class  pbrRef
{

    public Vector3 BaseColor;
    public float Metalness;
    public float Smoothness;

    public pbrRef(Vector3 BaseColor,float Metalness,float Smoothness)
    {

        this.BaseColor = BaseColor;
        this.Metalness = Metalness;
        this.Smoothness = Smoothness;
    }

}
public class PBRReference : OdinEditorWindow
{
    [MenuItem("TA/openShaderRef")]
    public static void openShaderRef()
    {
        var win = GetWindow<PBRReference>();
        win.position = GUIHelper.GetEditorWindowRect().AlignCenter(400, 700);
        
        //win.Show();
    }

    [InlineButton("LoadMaterial")] 
    public pbrRef brass = new pbrRef( new Vector3(1, 1, 1), 1, 1);
    private void OnGUI()
    {

        float dd;
        GUILayout.Button("111");
    }


    public void LoadMaterial()
    {
        Debug.Log("load value to material!");
    }
}
