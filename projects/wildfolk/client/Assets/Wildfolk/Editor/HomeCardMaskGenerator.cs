using System;
using System.IO;
using UnityEngine;

namespace Wildfolk.Editor
{
    internal static class HomeCardMaskGenerator
    {
        internal static void Ensure()
        {
            EnsureMask("home_remake_button_frame.png","home_remake_button_mask.png");
            EnsureMask("home_remake_tile_frame.png","home_remake_tile_mask.png");
        }

        private static void EnsureMask(string sourceName,string outputName)
        {
            var directory=Path.Combine(Application.dataPath,"Wildfolk/Art");
            var sourcePath=Path.Combine(directory,sourceName);
            var outputPath=Path.Combine(directory,outputName);
            if(!File.Exists(sourcePath))throw new FileNotFoundException("Cannot derive the home card mask without its frame art.",sourcePath);
            if(File.Exists(outputPath)&&File.GetLastWriteTimeUtc(outputPath)>=File.GetLastWriteTimeUtc(sourcePath))return;

            var source=new Texture2D(2,2,TextureFormat.RGBA32,false,true);
            try
            {
                if(!ImageConversion.LoadImage(source,File.ReadAllBytes(sourcePath)))throw new InvalidDataException("The home card frame PNG could not be decoded.");
                var width=source.width;var height=source.height;var pixels=source.GetPixels32();var count=pixels.Length;
                var exterior=new bool[count];var queue=new int[count];var tail=0;var head=0;
                void EnqueueIfClear(int index)
                {
                    if(exterior[index]||pixels[index].a>=24)return;
                    exterior[index]=true;queue[tail++]=index;
                }
                for(var x=0;x<width;x++){EnqueueIfClear(x);EnqueueIfClear((height-1)*width+x);}
                for(var y=0;y<height;y++){EnqueueIfClear(y*width);EnqueueIfClear(y*width+width-1);}
                while(head<tail)
                {
                    var index=queue[head++];var x=index%width;var y=index/width;
                    if(x>0)EnqueueIfClear(index-1);
                    if(x+1<width)EnqueueIfClear(index+1);
                    if(y>0)EnqueueIfClear(index-width);
                    if(y+1<height)EnqueueIfClear(index+width);
                }
                Array.Clear(queue,0,queue.Length);head=0;tail=0;
                var visited=new bool[count];var interior=new bool[count];var bestCount=0;
                for(var seed=0;seed<count;seed++)
                {
                    if(visited[seed]||exterior[seed]||pixels[seed].a>=24)continue;
                    head=0;tail=0;visited[seed]=true;queue[tail++]=seed;
                    while(head<tail)
                    {
                        var index=queue[head++];var x=index%width;var y=index/width;
                        void AddInterior(int neighbor)
                        {
                            if(visited[neighbor]||exterior[neighbor]||pixels[neighbor].a>=24)return;
                            visited[neighbor]=true;queue[tail++]=neighbor;
                        }
                        if(x>0)AddInterior(index-1);
                        if(x+1<width)AddInterior(index+1);
                        if(y>0)AddInterior(index-width);
                        if(y+1<height)AddInterior(index+width);
                    }
                    if(tail>bestCount)
                    {
                        bestCount=tail;Array.Clear(interior,0,interior.Length);
                        for(var i=0;i<tail;i++)interior[queue[i]]=true;
                    }
                }
                var outputPixels=new Color32[count];
                for(var y=0;y<height;y++)
                for(var x=0;x<width;x++)
                {
                    var inset=true;
                    for(var dy=-2;dy<=2&&inset;dy++)
                    for(var dx=-2;dx<=2;dx++)
                    {
                        var sx=x+dx;var sy=y+dy;
                        if(sx<0||sx>=width||sy<0||sy>=height||!interior[sy*width+sx]){inset=false;break;}
                    }
                    outputPixels[y*width+x]=new Color32(255,255,255,inset?(byte)255:(byte)0);
                }
                var mask=new Texture2D(width,height,TextureFormat.RGBA32,false,true);
                try
                {
                    mask.SetPixels32(outputPixels);mask.Apply(false,false);
                    Directory.CreateDirectory(directory);File.WriteAllBytes(outputPath,mask.EncodeToPNG());
                }
                finally{UnityEngine.Object.DestroyImmediate(mask);}
            }
            finally{UnityEngine.Object.DestroyImmediate(source);}
        }
    }
}
