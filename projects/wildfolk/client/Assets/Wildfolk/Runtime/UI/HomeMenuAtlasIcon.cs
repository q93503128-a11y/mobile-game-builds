using UnityEngine;
using UnityEngine.UI;

namespace Wildfolk
{
    [ExecuteAlways]
    public sealed class HomeMenuAtlasIcon : MonoBehaviour
    {
        public Texture2D Atlas;
        public int Index;
        public int Columns=3,Rows=3;
        private Sprite sprite;
        private Image image;

        private void OnEnable()=>RefreshSprite();
        private void OnValidate()=>RefreshSprite();
        private void OnDisable()=>ReleaseSprite();

        public void RefreshSprite()
        {
            if(image==null)image=GetComponent<Image>();
            ReleaseSprite();
            if(image==null||Atlas==null||Columns<1||Rows<1||Index<0||Index>=Columns*Rows)return;
            var width=Atlas.width/(float)Columns;
            var height=Atlas.height/(float)Rows;
            var column=Index%Columns;
            var rowFromTop=Index/Columns;
            var rowFromBottom=Rows-1-rowFromTop;
            var rect=new Rect(column*width,rowFromBottom*height,width,height);
            sprite=Sprite.Create(Atlas,rect,new Vector2(.5f,.5f),100,0,SpriteMeshType.FullRect);
            sprite.name="Home Menu Icon "+Index;
            image.sprite=sprite;
            image.preserveAspect=true;
            image.raycastTarget=false;
        }

        private void ReleaseSprite()
        {
            if(image!=null&&image.sprite==sprite)image.sprite=null;
            if(sprite==null)return;
            if(Application.isPlaying)Destroy(sprite);else DestroyImmediate(sprite);
            sprite=null;
        }
    }
}
