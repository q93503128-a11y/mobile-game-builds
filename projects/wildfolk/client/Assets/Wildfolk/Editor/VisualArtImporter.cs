using System;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace Wildfolk.Editor
{
    internal static class VisualArtImporter
    {
        internal const string ArtPath = "Assets/Wildfolk/Art/";

        internal static void Import()
        {
            HomeCardMaskGenerator.Ensure();
            AssetDatabase.Refresh();
            foreach (var file in Directory.GetFiles(ArtPath, "*.png"))
            {
                var path = file.Replace('\\', '/');
                if(path==JournalSymbolAssets.Path){JournalSymbolAssets.Import();continue;}
                var importer = (TextureImporter)AssetImporter.GetAtPath(path);
                var fileName=Path.GetFileName(path);
                var menuSurface=fileName.StartsWith("menu_a_",StringComparison.Ordinal);
                var inventorySurface=fileName.StartsWith("inventory_",StringComparison.Ordinal);
                var homeSurface=fileName.StartsWith("home_remake_",StringComparison.Ordinal);
                var homeCurrency=homeSurface&&fileName.StartsWith("home_remake_currency_",StringComparison.Ordinal);
                var maxTextureSize=homeCurrency?1024:4096;
                // 2x menu exports use PPU 200; generated home art uses PPU 300 so its thick painted edges stay proportionate when sliced.
                var ppu=fileName=="ground.png" ? 2560f/48f : menuSurface ? 200f : homeSurface ? 300f : 100f;
                var border=fileName=="panel.png" ? new Vector4(18,18,18,18)
                    : menuSurface && fileName=="menu_a_dialog_frame.png" ? new Vector4(64,64,64,64)
                    : homeSurface && (fileName=="home_remake_button_frame.png"||fileName=="home_remake_button_mask.png") ? new Vector4(90,60,90,60)
                    : homeSurface && (fileName=="home_remake_tile_frame.png"||fileName=="home_remake_tile_mask.png") ? new Vector4(60,60,60,60)
                    : inventorySurface && fileName=="inventory_panel.png" ? new Vector4(16,16,16,16)
                    : inventorySurface && fileName=="inventory_slot.png" ? new Vector4(10,10,10,10)
                    : inventorySurface && fileName=="inventory_selected_slot.png" ? new Vector4(10,10,10,10)
                    : inventorySurface && fileName=="inventory_button.png" ? new Vector4(14,10,14,10)
                    : inventorySurface && fileName=="inventory_rail.png" ? new Vector4(10,10,10,10)
                    : menuSurface ? new Vector4(96,56,96,56) : Vector4.zero;
                var settings=new TextureImporterSettings();importer.ReadTextureSettings(settings);
                var meshReady=!menuSurface&&!inventorySurface&&!homeSurface||settings.spriteMeshType==SpriteMeshType.FullRect;
                if(importer.textureType==TextureImporterType.Sprite && importer.spriteImportMode==SpriteImportMode.Single && Mathf.Approximately(importer.spritePixelsPerUnit,ppu) && importer.alphaIsTransparency && !importer.mipmapEnabled && importer.filterMode==FilterMode.Bilinear && importer.wrapMode==TextureWrapMode.Clamp && importer.textureCompression==TextureImporterCompression.CompressedHQ && importer.maxTextureSize==maxTextureSize && importer.spriteBorder==border && meshReady)continue;
                importer.textureType = TextureImporterType.Sprite;
                importer.spriteImportMode = SpriteImportMode.Single;
                importer.spritePixelsPerUnit = ppu;
                importer.alphaIsTransparency = true;
                importer.mipmapEnabled = false;
                importer.filterMode = FilterMode.Bilinear;
                importer.wrapMode = TextureWrapMode.Clamp;
                importer.textureCompression = TextureImporterCompression.CompressedHQ;
                importer.maxTextureSize = maxTextureSize;
                importer.spriteBorder = border;
                if(menuSurface||inventorySurface||homeSurface){importer.ReadTextureSettings(settings);settings.spriteMeshType=SpriteMeshType.FullRect;importer.SetTextureSettings(settings);}
                importer.SaveAndReimport();
            }
        }

        internal static Sprite Sprite(string name) => AssetDatabase.LoadAssetAtPath<Sprite>(ArtPath + name + ".png");
    }
}
