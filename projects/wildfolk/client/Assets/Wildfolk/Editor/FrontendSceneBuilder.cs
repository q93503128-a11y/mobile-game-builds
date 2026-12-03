using System;
using UnityEditor;
using UnityEditor.Events;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.InputSystem.UI;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using Wildfolk.Presentation;
using static Wildfolk.Editor.GameplayUiFactory;
namespace Wildfolk.Editor
{
    public static class FrontendSceneBuilder
    {
        public const string ScenePath="Assets/Wildfolk/Scenes/MainMenu.unity";
        [MenuItem("Wildfolk/Build Home Scene")]
        public static void Build()
        {
            if(EditorApplication.isPlaying || SceneManager.GetActiveScene().isDirty)throw new InvalidOperationException("Stop Play Mode and save the scene first.");
            VisualArtImporter.Import();
            if(SceneManager.GetActiveScene().path!=GameplaySceneBuilder.ScenePath)EditorSceneManager.OpenScene(GameplaySceneBuilder.ScenePath);
            var saves=UnityEngine.Object.FindFirstObjectByType<WorldSaveService>();
            var rules=AssetDatabase.LoadAssetAtPath<SaveGameRules>("Assets/Wildfolk/Resources/SaveGameRules.asset");
            if(rules==null){rules=ScriptableObject.CreateInstance<SaveGameRules>();AssetDatabase.CreateAsset(rules,"Assets/Wildfolk/Resources/SaveGameRules.asset");}
            rules.Catalog=saves.Catalog;rules.World=saves.World.Definition;rules.Animals=saves.World.Animals.Definition;rules.Clock=saves.Clock.Definition;
            rules.Player=AssetDatabase.LoadAssetAtPath<GameObject>("Assets/Wildfolk/Prefabs/Player.prefab").GetComponent<PlayerInventory>();
            var spawner=saves.GetComponent<ZombieSpawner>();rules.Night=spawner.Definition;rules.NightPrefabs=new[]{spawner.Prefab,spawner.SecondaryPrefab};
            rules.Goblin=saves.GetComponent<GoblinSpawner>().Prefab;rules.Camps=saves.GetComponent<GoblinSpawner>().CampDefinition;
            saves.Rules=rules;EditorUtility.SetDirty(rules);
            foreach(var portrait in UnityEngine.Object.FindObjectsByType<PlayerPortrait>(FindObjectsInactive.Include,FindObjectsSortMode.None))QualityUiBuilder.AlignHands(portrait,saves.Player);
            var pause=UnityEngine.Object.FindFirstObjectByType<PauseMenu>(FindObjectsInactive.Include);SurvivalUiBuilder.ConfigurePauseActions(pause.Menu.transform,saves);
            EditorSceneManager.SaveScene(SceneManager.GetActiveScene());
            var sourceInput=UnityEngine.Object.FindFirstObjectByType<InputSystemUIInputModule>();var uiActions=sourceInput.actionsAsset;var point=sourceInput.point;var click=sourceInput.leftClick;
            var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
            var camera=new GameObject("Main Camera",typeof(Camera),typeof(AudioListener)).GetComponent<Camera>();camera.tag="MainCamera";camera.orthographic=true;camera.orthographicSize=9;camera.transform.position=new Vector3(0,0,-10);camera.backgroundColor=new Color32(62,80,49,255);
            var services=new GameObject("Home Preferences");var prefs=services.AddComponent<UserPreferences>();var audio=services.AddComponent<GameAudio>();audio.Preferences=prefs;
            var canvas=new GameObject("Home Canvas",typeof(RectTransform),typeof(Canvas),typeof(CanvasScaler),typeof(GraphicRaycaster));canvas.GetComponent<Canvas>().renderMode=RenderMode.ScreenSpaceOverlay;
            var scaler=canvas.GetComponent<CanvasScaler>();scaler.uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize;scaler.referenceResolution=new Vector2(1920,1080);scaler.matchWidthOrHeight=.5f;
            EnsureHomeBackground(canvas.transform);
            var shade=Image("Atmosphere",canvas.transform,"white",new Vector2(.5f,.5f),Vector2.zero,Vector2.zero);var shadeRect=(RectTransform)shade.transform;shadeRect.anchorMin=Vector2.zero;shadeRect.anchorMax=Vector2.one;shadeRect.offsetMin=shadeRect.offsetMax=Vector2.zero;shade.color=new Color(0.025f,.035f,.025f,.035f);shade.transform.SetAsLastSibling();
            var safe=Rect("Safe Area",canvas.transform,Vector2.zero,Vector2.zero,Vector2.zero);safe.anchorMax=Vector2.one;safe.offsetMin=safe.offsetMax=Vector2.zero;safe.gameObject.AddComponent<SafeAreaLayout>();
            var home=canvas.AddComponent<HomeScreen>();home.Rules=rules;home.Preferences=prefs;
            var menu=Rect("Home",safe,new Vector2(.5f,.5f),Vector2.zero,Vector2.zero);menu.anchorMin=Vector2.zero;menu.anchorMax=Vector2.one;menu.offsetMin=menu.offsetMax=Vector2.zero;home.Menu=menu.gameObject;
            var brand=Image(L.Text("brand.name"),menu,"home_remake_wordmark",new Vector2(.5f,.5f),new Vector2(-405,255),new Vector2(660,174));brand.preserveAspect=true;
            var panel=Image("Field Journal",menu,"lowfire_journal",new Vector2(.77f,.5f),Vector2.zero,new Vector2(700,950),true);
            var heading=Text("Menu Title",panel.transform,"home.camp",new Vector2(0,365),new Vector2(530,56),32,TextAnchor.MiddleLeft);heading.color=Ink;
            home.ContinueButton=JournalAction(panel.transform,"Continue","home.continue",new Vector2(0,260),new Vector2(530,132),home.TryContinue,true);
            home.SaveSummary=Text("Saved World",panel.transform,"",new Vector2(0,165),new Vector2(530,54),28,TextAnchor.MiddleLeft);home.SaveSummary.color=Ink;
            foreach(var y in new[]{125f,-10f,-145f}){var rule=Image("Page Rule",panel.transform,"white",new Vector2(.5f,.5f),new Vector2(26,y),new Vector2(418,1));rule.color=new Color32(158,147,115,180);}
            home.SingleButton=JournalAction(panel.transform,"Single Player","home.single",new Vector2(0,60),new Vector2(530,120),home.SinglePlayer,false);
            home.MultiplayerButton=JournalAction(panel.transform,"Multiplayer","home.multi",new Vector2(0,-75),new Vector2(530,120),home.OpenMultiplayer,false);
            home.SettingsButton=JournalAction(panel.transform,"Settings","ui.settings.title",new Vector2(-44,-235),new Vector2(300,72),home.OpenSettings,false);
            home.Status=Text("Save Status",panel.transform,"",new Vector2(0,-427),new Vector2(530,52),26,TextAnchor.MiddleLeft);home.Status.color=new Color32(106,57,38,255);
            home.Settings=SurvivalUiBuilder.Settings(safe,prefs,home.ShowHome);home.Settings.SetActive(false);
            home.Multiplayer=MultiplayerUiBuilder.Build(safe,home);home.Multiplayer.SetActive(false);
            var confirm=QualityUiBuilder.Surface(safe,"New World Confirmation",new Vector2(1000,620),out home.Confirm);
            Text("Title",confirm.transform,"home.confirm_title",new Vector2(0,240),new Vector2(850,80),44);
            Text("Message",confirm.transform,"home.confirm_body",new Vector2(0,65),new Vector2(850,220),34);
            Action(confirm.transform,"Cancel","ui.action.cancel",new Vector2(-230,-205),new Vector2(340,72),home.ShowHome,false);
            Action(confirm.transform,"Start New World","home.new_action",new Vector2(190,-205),new Vector2(400,72),home.BeginNew,true);home.Confirm.SetActive(false);
            var events=new GameObject("EventSystem",typeof(EventSystem),typeof(InputSystemUIInputModule));events.GetComponent<EventSystem>().sendNavigationEvents=false;var input=events.GetComponent<InputSystemUIInputModule>();input.UnassignActions();input.actionsAsset=uiActions;input.point=point;input.leftClick=click;
            ApplyMenuVisuals(home);
            EditorSceneManager.SaveScene(scene,ScenePath);EditorBuildSettings.scenes=new[]{new EditorBuildSettingsScene(ScenePath,true),new EditorBuildSettingsScene(GameplaySceneBuilder.ScenePath,true),new EditorBuildSettingsScene(MultiplayerSceneBuilder.ScenePath,true)};AssetDatabase.SaveAssets();AccountUiBuilder.Build();
        }
        [MenuItem("Wildfolk/Apply Main Menu Visual Pilot")]
        public static void ApplyVisualPilot()
        {
            if(EditorApplication.isPlaying||SceneManager.GetActiveScene().isDirty)throw new InvalidOperationException("Stop Play Mode and save the scene first.");
            var scene=EditorSceneManager.OpenScene(ScenePath);var home=UnityEngine.Object.FindFirstObjectByType<HomeScreen>(FindObjectsInactive.Include);
            if(home==null)throw new InvalidOperationException("MainMenu has no HomeScreen.");
            VisualArtImporter.Import();ApplyMenuVisuals(home);EditorSceneManager.MarkSceneDirty(scene);EditorSceneManager.SaveScene(scene);AssetDatabase.SaveAssets();
        }
        internal static void ApplyMenuVisuals(HomeScreen home)
        {
            if(home==null||home.Menu==null)throw new InvalidOperationException("Home menu references are missing.");
            home.PrimaryDefault=VisualArtImporter.Sprite("home_remake_button_frame");home.PrimaryPressed=home.PrimaryDefault;home.PrimaryDisabled=home.PrimaryDefault;
            home.SecondaryDefault=VisualArtImporter.Sprite("home_remake_tile_frame");home.SecondarySelected=home.SecondaryDefault;home.SecondaryPressed=home.SecondaryDefault;home.SecondaryDisabled=home.SecondaryDefault;
            home.DialogFrame=VisualArtImporter.Sprite("menu_a_dialog_frame");
            var menu=home.Menu.transform;var field=menu.Find("Field Journal") as RectTransform;var records=menu.Find("Camp Records") as RectTransform;
            if(field==null)throw new InvalidOperationException("MainMenu is missing the Home action container.");
            var fieldImage=field.GetComponent<Image>();if(fieldImage!=null){fieldImage.enabled=false;fieldImage.raycastTarget=false;}
            if(records!=null)
            {
                var recordsImage=records.GetComponent<Image>();if(recordsImage!=null){recordsImage.enabled=false;recordsImage.color=Color.clear;recordsImage.raycastTarget=false;}
            }
            foreach(Transform child in field)if(child.name=="Page Rule")child.gameObject.SetActive(false);

            var brand=menu.Find("Lowfire")?.GetComponent<Image>();
            if(brand!=null)
            {
                brand.sprite=VisualArtImporter.Sprite("home_remake_wordmark");brand.preserveAspect=true;brand.raycastTarget=false;
            }
            var heading=field.Find("Menu Title")??menu.Find("Menu Title");
            if(heading!=null)heading.gameObject.SetActive(false);
            if(home.Status!=null)
            {
                home.Status.color=new Color32(255,206,164,255);home.Status.fontSize=26;home.Status.alignment=TextAnchor.MiddleCenter;home.Status.resizeTextForBestFit=true;home.Status.resizeTextMinSize=21;home.Status.resizeTextMaxSize=26;home.Status.raycastTarget=false;
            }
            if(home.SaveSummary!=null)
            {
                home.SaveSummary.color=new Color32(255,244,215,255);home.SaveSummary.alignment=TextAnchor.MiddleCenter;home.SaveSummary.fontSize=30;home.SaveSummary.raycastTarget=false;
                var outline=home.SaveSummary.GetComponent<Outline>()??home.SaveSummary.gameObject.AddComponent<Outline>();outline.effectColor=new Color(.08f,.045f,.025f,.96f);outline.effectDistance=new Vector2(1.2f,-1.2f);outline.useGraphicAlpha=true;
                var shadow=home.SaveSummary.GetComponent<Shadow>()??home.SaveSummary.gameObject.AddComponent<Shadow>();shadow.effectColor=new Color(.08f,.045f,.025f,.82f);shadow.effectDistance=new Vector2(0,-1.8f);shadow.useGraphicAlpha=true;
            }

            if(home.ClassButton==null)home.ClassButton=FindButton(field,"Class Journal Entry");
            var oldProfileButton=FindButton(field,"Account Entry");
            if(oldProfileButton!=null)oldProfileButton.gameObject.SetActive(false);
            home.GemStoreButton=records==null?null:FindButton(records,"Gem Balance");
            home.AchievementButton=records==null?null:FindButton(records,"Direct Achievements");
            home.AttendanceButton=records==null?null:FindButton(records,"Direct Attendance");
            ApplyMenuButton(home,home.ContinueButton,true,0,0);ApplyMenuButton(home,home.SingleButton,false,1,1);
            ApplyMenuButton(home,home.MultiplayerButton,false,2,2);ApplyMenuButton(home,home.SettingsButton,false,4,-1);
            ApplyMenuButton(home,home.ClassButton,false,3,-1);
            ApplyMenuButton(home,home.GemStoreButton,false,6,-1);ApplyMenuButton(home,home.AchievementButton,false,7,-1);ApplyMenuButton(home,home.AttendanceButton,false,8,-1);
            EnsurePrimaryActionPlaque(home.ContinueButton,home.PrimaryDefault);
            EnsurePrimaryActionPlaque(home.SingleButton,home.PrimaryDefault);
            EnsureHomeBackground(home.GetComponentInParent<Canvas>()?.transform);
            EnsureHomeHud(home);
            EnsureProfilePanelButton(home);
            ApplyHomeTypography(home);
            home.AchievementBadge=EnsureBadge(home.AchievementButton,home.AchievementBadge);
            home.AttendanceBadge=EnsureBadge(home.AttendanceButton,home.AttendanceBadge);
            ApplyConfirmation(home);
            home.RefreshMenuLayout();
            home.RefreshHomeHud();
        }
        private static void ConfigureContainer(RectTransform rect,Vector2 min,Vector2 max)
        {rect.anchorMin=min;rect.anchorMax=max;rect.offsetMin=rect.offsetMax=Vector2.zero;rect.pivot=Vector2.one*.5f;}
        private static Button FindButton(Transform parent,string name)=>parent.Find(name)?.GetComponent<Button>();
        private static void ApplyMenuButton(HomeScreen home,Button button,bool primary,int iconIndex,int artIndex)
        {
            if(button==null)return;
            var baseImage=button.GetComponent<Image>();if(baseImage!=null){baseImage.enabled=true;baseImage.raycastTarget=true;baseImage.color=Color.clear;}
            var hero=button==home.ContinueButton||button==home.SingleButton||button==home.MultiplayerButton;
            var utility=button==home.GemStoreButton||button==home.AchievementButton||button==home.AttendanceButton;
            var navigationButton=button==home.ClassButton||button==home.SettingsButton;
            var raw=FindDeep(button.transform,"Card Art")?.GetComponent<RawImage>();
            if(raw==null)
            {
                var go=new GameObject("Card Art",typeof(RectTransform),typeof(RawImage));go.transform.SetParent(button.transform,false);go.transform.SetAsFirstSibling();raw=go.GetComponent<RawImage>();
            }
            var atlas=AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/Wildfolk/Art/home_remake_cards.png");
            raw.texture=atlas;raw.uvRect=new Rect(Mathf.Clamp(artIndex,0,2)/3f,0,1f/3f,1);raw.color=Color.white;raw.raycastTarget=false;raw.maskable=true;raw.gameObject.SetActive(artIndex>=0&&atlas!=null);
            var shade=FindDeep(button.transform,"Card Shade")?.GetComponent<Image>();
            if(shade==null)shade=Image("Card Shade",button.transform,"white",Vector2.one*.5f,Vector2.zero,Vector2.zero);
            if(hero)
            {
                var maskRect=button.transform.Find("Card Art Mask") as RectTransform;
                if(maskRect==null){var go=new GameObject("Card Art Mask",typeof(RectTransform),typeof(Image),typeof(Mask));maskRect=go.GetComponent<RectTransform>();maskRect.SetParent(button.transform,false);}
                maskRect.anchorMin=Vector2.zero;maskRect.anchorMax=Vector2.one;maskRect.offsetMin=maskRect.offsetMax=Vector2.zero;
                var maskImage=maskRect.GetComponent<Image>();maskImage.sprite=VisualArtImporter.Sprite("home_remake_button_mask");maskImage.type=UnityEngine.UI.Image.Type.Sliced;maskImage.color=Color.white;maskImage.raycastTarget=false;
                var stencil=maskRect.GetComponent<Mask>();stencil.showMaskGraphic=false;
                raw.transform.SetParent(maskRect,false);shade.transform.SetParent(maskRect,false);maskRect.SetAsFirstSibling();
                var artRect=raw.rectTransform;artRect.anchorMin=Vector2.zero;artRect.anchorMax=Vector2.one;artRect.offsetMin=artRect.offsetMax=Vector2.zero;
                var shadeRect=shade.rectTransform;shadeRect.anchorMin=Vector2.zero;shadeRect.anchorMax=Vector2.one;shadeRect.offsetMin=shadeRect.offsetMax=Vector2.zero;
            }
            else
            {
                raw.transform.SetParent(button.transform,false);shade.transform.SetParent(button.transform,false);
                var shadeRect=shade.rectTransform;shadeRect.anchorMin=Vector2.zero;shadeRect.anchorMax=Vector2.one;shadeRect.offsetMin=shadeRect.offsetMax=Vector2.zero;
                if(navigationButton)
                {
                    var interior=button.transform.Find("Button Interior Mask") as RectTransform;
                    if(interior==null){var go=new GameObject("Button Interior Mask",typeof(RectTransform),typeof(Image),typeof(Mask));interior=go.GetComponent<RectTransform>();interior.SetParent(button.transform,false);}
                    interior.anchorMin=Vector2.zero;interior.anchorMax=Vector2.one;interior.offsetMin=interior.offsetMax=Vector2.zero;
                    var interiorImage=interior.GetComponent<Image>();interiorImage.sprite=VisualArtImporter.Sprite("home_remake_tile_mask");interiorImage.type=UnityEngine.UI.Image.Type.Sliced;interiorImage.color=Color.white;interiorImage.raycastTarget=false;
                    interior.GetComponent<Mask>().showMaskGraphic=false;
                    shade.transform.SetParent(interior,false);shadeRect=shade.rectTransform;shadeRect.anchorMin=Vector2.zero;shadeRect.anchorMax=Vector2.one;shadeRect.offsetMin=shadeRect.offsetMax=Vector2.zero;
                    interior.SetAsFirstSibling();
                }
            }
            shade.color=artIndex>=0?new Color(.035f,.045f,.035f,.36f):navigationButton?new Color(.075f,.052f,.033f,.58f):new Color32(38,27,19,255);
            shade.raycastTarget=false;shade.gameObject.SetActive(hero||navigationButton||(!utility&&!home.ClassButton&&!home.SettingsButton&&artIndex<0));
            shade.transform.SetSiblingIndex(hero?1:0);
            var frame=button.transform.Find("Card Frame")?.GetComponent<Image>();
            if(frame==null)frame=Image("Card Frame",button.transform,"white",Vector2.one*.5f,Vector2.zero,Vector2.zero,true);
            frame.rectTransform.anchorMin=Vector2.zero;frame.rectTransform.anchorMax=Vector2.one;frame.rectTransform.offsetMin=frame.rectTransform.offsetMax=Vector2.zero;
            frame.sprite=hero?home.PrimaryDefault:home.SecondaryDefault;frame.type=UnityEngine.UI.Image.Type.Sliced;frame.color=navigationButton?new Color(1,1,1,.92f):Color.white;frame.raycastTarget=true;frame.preserveAspect=false;frame.enabled=true;frame.transform.SetSiblingIndex(1);
            home.SetButtonSurface(button,primary);
            var actionIcon=button.transform.Find("Action Icon");var legacyIcon=button.transform.Find("Navigation Symbol");
            var icon=actionIcon??legacyIcon;
            if(actionIcon!=null&&legacyIcon!=null&&actionIcon!=legacyIcon)legacyIcon.gameObject.SetActive(false);
            if(icon!=null)
            {
                var image=icon.GetComponent<Image>();if(image!=null&&iconIndex>=0)
                {
                    var iconAtlas=AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/Wildfolk/Art/home_remake_icons.png");
                    var atlasIcon=image.GetComponent<HomeMenuAtlasIcon>()??image.gameObject.AddComponent<HomeMenuAtlasIcon>();
                    atlasIcon.Atlas=iconAtlas;atlasIcon.Index=iconIndex;atlasIcon.Columns=3;atlasIcon.Rows=3;atlasIcon.RefreshSprite();
                    image.color=Color.white;image.preserveAspect=true;image.raycastTarget=false;
                }
                else if(icon!=null)icon.gameObject.SetActive(false);
            }
            var connection=button.transform.Find("Connection");if(connection!=null)connection.gameObject.SetActive(false);
            var arrow=button.transform.Find("Open");if(arrow!=null)arrow.gameObject.SetActive(false);
            var label=button.transform.Find("Label")?.GetComponent<Text>()??button.GetComponentInChildren<Text>(true);if(label!=null)
            {
                label.color=new Color32(255,244,215,255);label.raycastTarget=false;
                var outline=label.GetComponent<Outline>()??label.gameObject.AddComponent<Outline>();outline.effectColor=new Color(.10f,.055f,.025f,.95f);outline.effectDistance=new Vector2(2,-2);outline.useGraphicAlpha=true;
                var shadow=label.GetComponent<Shadow>()??label.gameObject.AddComponent<Shadow>();shadow.effectColor=new Color(.08f,.045f,.025f,.82f);shadow.effectDistance=new Vector2(0,-1.5f);shadow.useGraphicAlpha=true;
            }
        }
        private static void EnsurePrimaryActionPlaque(Button button,Sprite frameSprite)
        {
            if(button==null)return;
            var rect=button.transform.Find("Action Detail Plaque") as RectTransform;
            if(rect==null){var go=new GameObject("Action Detail Plaque",typeof(RectTransform),typeof(Image));rect=go.GetComponent<RectTransform>();rect.SetParent(button.transform,false);}
            var image=rect.GetComponent<Image>();image.sprite=frameSprite;image.type=UnityEngine.UI.Image.Type.Sliced;image.color=Color.white;image.raycastTarget=false;
            var mask=rect.Find("Detail Plaque Interior") as RectTransform;
            if(mask==null){var go=new GameObject("Detail Plaque Interior",typeof(RectTransform),typeof(Image),typeof(Mask));mask=go.GetComponent<RectTransform>();mask.SetParent(rect,false);}
            mask.anchorMin=Vector2.zero;mask.anchorMax=Vector2.one;mask.offsetMin=new Vector2(12,12);mask.offsetMax=new Vector2(-12,-12);
            var maskImage=mask.GetComponent<Image>();maskImage.sprite=VisualArtImporter.Sprite("home_remake_button_mask");maskImage.type=UnityEngine.UI.Image.Type.Sliced;maskImage.color=Color.white;maskImage.raycastTarget=false;
            mask.GetComponent<Mask>().showMaskGraphic=false;
            var fill=mask.Find("Detail Plaque Fill")?.GetComponent<Image>();
            if(fill==null)fill=Image("Detail Plaque Fill",mask,"white",Vector2.one*.5f,Vector2.zero,Vector2.zero);
            var fillRect=fill.rectTransform;fillRect.anchorMin=Vector2.zero;fillRect.anchorMax=Vector2.one;fillRect.offsetMin=fillRect.offsetMax=Vector2.zero;
            fill.color=new Color32(39,27,18,205);fill.raycastTarget=false;
            var frame=button.transform.Find("Card Frame");rect.SetSiblingIndex(frame==null?0:frame.GetSiblingIndex()+1);
        }
        private static void EnsureHomeBackground(Transform canvas)
        {
            if(canvas==null)return;
            var oldWorld=GameObject.Find("Quiet Woodland");if(oldWorld!=null)UnityEngine.Object.DestroyImmediate(oldWorld);
            var root=canvas.Find("Home Campsite Background") as RectTransform;
            if(root==null){var go=new GameObject("Home Campsite Background",typeof(RectTransform),typeof(Image),typeof(AspectRatioFitter));root=go.GetComponent<RectTransform>();root.SetParent(canvas,false);}
            root.anchorMin=Vector2.zero;root.anchorMax=Vector2.one;root.offsetMin=root.offsetMax=Vector2.zero;root.SetAsFirstSibling();
            var image=root.GetComponent<Image>();image.sprite=VisualArtImporter.Sprite("home_remake_background");image.type=UnityEngine.UI.Image.Type.Simple;image.color=Color.white;image.raycastTarget=false;
            var aspect=root.GetComponent<AspectRatioFitter>();aspect.aspectMode=AspectRatioFitter.AspectMode.EnvelopeParent;aspect.aspectRatio=1672f/941f;
        }
        private static RectTransform EnsureRect(Transform parent,string name,Vector2 min,Vector2 max)
        {
            var rect=parent.Find(name) as RectTransform;
            if(rect==null){var go=new GameObject(name,typeof(RectTransform));rect=go.GetComponent<RectTransform>();rect.SetParent(parent,false);}
            rect.anchorMin=min;rect.anchorMax=max;rect.offsetMin=rect.offsetMax=Vector2.zero;rect.pivot=Vector2.one*.5f;return rect;
        }
        private static Image EnsurePanel(Transform parent,string name,Vector2 min,Vector2 max,Sprite frame)
        {
            var rect=EnsureRect(parent,name,min,max);var fill=rect.GetComponent<Image>()??rect.gameObject.AddComponent<Image>();
            fill.sprite=VisualArtImporter.Sprite("white");fill.color=Color.clear;fill.raycastTarget=false;
            var interior=rect.Find("Panel Interior Mask") as RectTransform;
            if(interior==null){var go=new GameObject("Panel Interior Mask",typeof(RectTransform),typeof(Image),typeof(Mask));interior=go.GetComponent<RectTransform>();interior.SetParent(rect,false);}
            interior.anchorMin=Vector2.zero;interior.anchorMax=Vector2.one;interior.offsetMin=interior.offsetMax=Vector2.zero;
            var interiorImage=interior.GetComponent<Image>();interiorImage.sprite=VisualArtImporter.Sprite("home_remake_tile_mask");interiorImage.type=UnityEngine.UI.Image.Type.Sliced;interiorImage.color=Color.white;interiorImage.raycastTarget=false;
            interior.GetComponent<Mask>().showMaskGraphic=false;
            var interiorFill=interior.Find("Panel Interior Fill")?.GetComponent<Image>();
            if(interiorFill==null)interiorFill=Image("Panel Interior Fill",interior,"white",Vector2.one*.5f,Vector2.zero,Vector2.zero);
            var interiorFillRect=interiorFill.rectTransform;interiorFillRect.anchorMin=Vector2.zero;interiorFillRect.anchorMax=Vector2.one;interiorFillRect.offsetMin=interiorFillRect.offsetMax=Vector2.zero;
            interiorFill.color=new Color32(39,29,22,228);interiorFill.raycastTarget=false;interior.SetAsFirstSibling();
            var trim=rect.Find("Wood Frame") as RectTransform;
            if(trim==null){var go=new GameObject("Wood Frame",typeof(RectTransform),typeof(Image));trim=go.GetComponent<RectTransform>();trim.SetParent(rect,false);}
            trim.anchorMin=Vector2.zero;trim.anchorMax=Vector2.one;trim.offsetMin=trim.offsetMax=Vector2.zero;
            var edge=trim.GetComponent<Image>();edge.sprite=frame;edge.type=UnityEngine.UI.Image.Type.Sliced;edge.color=Color.white;edge.raycastTarget=false;
            trim.SetSiblingIndex(1);
            return fill;
        }
        private static Text EnsureHudText(Transform parent,string name,Vector2 min,Vector2 max,int fontSize,TextAnchor alignment)
        {
            var text=parent.Find(name)?.GetComponent<Text>();
            if(text==null)text=Text(name,parent,string.Empty,Vector2.zero,new Vector2(100,40),fontSize,alignment);
            var rect=text.rectTransform;rect.anchorMin=min;rect.anchorMax=max;rect.offsetMin=rect.offsetMax=Vector2.zero;
            text.fontSize=fontSize;text.alignment=alignment;text.color=new Color32(255,242,208,255);text.resizeTextForBestFit=true;
            text.resizeTextMinSize=Mathf.Max(18,fontSize-7);text.resizeTextMaxSize=fontSize;text.horizontalOverflow=HorizontalWrapMode.Overflow;
            text.verticalOverflow=VerticalWrapMode.Truncate;text.raycastTarget=false;
            var outline=text.GetComponent<Outline>()??text.gameObject.AddComponent<Outline>();outline.effectColor=new Color(.10f,.055f,.025f,.95f);outline.effectDistance=new Vector2(1.5f,-1.5f);outline.useGraphicAlpha=true;
            return text;
        }
        private static Image EnsureAtlasImage(Transform parent,string name,Vector2 min,Vector2 max,Texture2D atlas,int index)
        {
            var image=parent.Find(name)?.GetComponent<Image>();
            if(image==null)image=Image(name,parent,"white",Vector2.one*.5f,Vector2.zero,Vector2.one);
            var rect=image.rectTransform;rect.anchorMin=min;rect.anchorMax=max;rect.offsetMin=rect.offsetMax=Vector2.zero;
            var source=image.GetComponent<HomeMenuAtlasIcon>()??image.gameObject.AddComponent<HomeMenuAtlasIcon>();source.Atlas=atlas;source.Index=index;source.Columns=3;source.Rows=3;source.RefreshSprite();
            image.preserveAspect=true;image.raycastTarget=false;image.color=Color.white;return image;
        }
        private static Image EnsureHudSprite(Transform parent,string name,Vector2 min,Vector2 max,string sprite)
        {
            var image=parent.Find(name)?.GetComponent<Image>();
            if(image==null)image=Image(name,parent,sprite,Vector2.one*.5f,Vector2.zero,Vector2.one);
            image.rectTransform.anchorMin=min;image.rectTransform.anchorMax=max;image.rectTransform.offsetMin=image.rectTransform.offsetMax=Vector2.zero;
            image.sprite=VisualArtImporter.Sprite(sprite);image.preserveAspect=true;image.raycastTarget=false;return image;
        }
        private static void EnsureHomeHud(HomeScreen home)
        {
            var menu=home.Menu.transform;var hud=EnsureRect(menu,"Home Status HUD",new Vector2(.455f,.84f),new Vector2(.985f,.98f));
            var frame=home.SecondaryDefault;
            var player=EnsurePanel(hud,"Survivor Panel",new Vector2(0,.02f),new Vector2(.36f,.98f),frame).transform;
            var gems=EnsurePanel(hud,"Gem Balance Panel",new Vector2(.38f,.02f),new Vector2(.68f,.98f),frame).transform;
            var gold=EnsurePanel(hud,"Gold Balance Panel",new Vector2(.70f,.02f),new Vector2(.99f,.98f),frame).transform;
            var icons=AssetDatabase.LoadAssetAtPath<Texture2D>("Assets/Wildfolk/Art/home_remake_icons.png");
            EnsureAtlasImage(player,"Survivor Portrait",new Vector2(.025f,.17f),new Vector2(.285f,.83f),icons,5);
            home.PlayerNameText=EnsureHudText(player,"Player Name",new Vector2(.31f,.50f),new Vector2(.97f,.83f),32,TextAnchor.MiddleLeft);
            home.PlayerLevelText=EnsureHudText(player,"Player Level",new Vector2(.31f,.17f),new Vector2(.97f,.47f),25,TextAnchor.MiddleLeft);
            EnsureHudSprite(gems,"Gem Icon",new Vector2(.06f,.12f),new Vector2(.37f,.88f),"home_remake_currency_gem");
            EnsureHudSprite(gold,"Gold Icon",new Vector2(.06f,.12f),new Vector2(.37f,.88f),"home_remake_currency_gold");
            home.GemBalanceText=EnsureHudText(gems,"Gem Amount",new Vector2(.40f,.06f),new Vector2(.96f,.94f),29,TextAnchor.MiddleCenter);
            home.GoldBalanceText=EnsureHudText(gold,"Gold Amount",new Vector2(.40f,.06f),new Vector2(.96f,.94f),29,TextAnchor.MiddleCenter);
        }
        private static void EnsureProfilePanelButton(HomeScreen home)
        {
            var panel=home.Menu.transform.Find("Home Status HUD/Survivor Panel");
            if(panel==null)throw new InvalidOperationException("Home HUD survivor panel is missing.");
            var button=panel.GetComponent<Button>()??panel.gameObject.AddComponent<Button>();
            var frame=panel.Find("Wood Frame")?.GetComponent<Image>();
            if(frame==null)throw new InvalidOperationException("Home HUD survivor frame is missing.");
            frame.raycastTarget=true;button.targetGraphic=frame;button.transition=Selectable.Transition.ColorTint;
            while(button.onClick.GetPersistentEventCount()>0)UnityEventTools.RemovePersistentListener(button.onClick,0);
            var economy=home.GetComponent<EconomyScreen>();
            var account=home.GetComponent<AccountProfileScreen>();
            if(economy!=null)UnityEventTools.AddPersistentListener(button.onClick,economy.OpenHub);
            else if(account!=null)UnityEventTools.AddPersistentListener(button.onClick,account.Open);
            else throw new InvalidOperationException("No existing profile destination is attached to HomeScreen.");
            home.ProfileButton=button;
        }
        private static void ApplyHomeTypography(HomeScreen home)
        {
            var root="Assets/Wildfolk/Resources/Fonts/SUIT/";
            var regular=AssetDatabase.LoadAssetAtPath<Font>(root+"SUIT-Regular.ttf");
            var semibold=AssetDatabase.LoadAssetAtPath<Font>(root+"SUIT-SemiBold.ttf");
            var bold=AssetDatabase.LoadAssetAtPath<Font>(root+"SUIT-Bold.ttf");
            if(regular==null||semibold==null||bold==null)throw new InvalidOperationException("SUIT home fonts have not imported.");
            foreach(var label in home.Menu.GetComponentsInChildren<Text>(true))
            {
                var owner=label.GetComponentInParent<Button>();
                var hero=owner==home.ContinueButton||owner==home.SingleButton||owner==home.MultiplayerButton;
                var identity=label==home.PlayerNameText||label==home.PlayerLevelText||label==home.GemBalanceText||label==home.GoldBalanceText;
                var utility=owner==home.ClassButton||owner==home.SettingsButton||owner==home.GemStoreButton||owner==home.AchievementButton||owner==home.AttendanceButton;
                label.font=hero?bold:identity||utility?semibold:regular;
                label.fontStyle=FontStyle.Normal;
            }
        }
        private static GameObject EnsureBadge(Button button,GameObject existing)
        {
            if(button==null)return null;
            var badge=existing!=null?existing:button.transform.Find("Notification Badge")?.gameObject;
            if(badge==null){var image=Image("Notification Badge",button.transform,"journal_seal",Vector2.one*.5f,new Vector2(0,0),new Vector2(34,34));badge=image.gameObject;}
            var graphic=badge.GetComponent<Image>()??badge.AddComponent<Image>();graphic.sprite=VisualArtImporter.Sprite("journal_seal");graphic.color=new Color32(236,63,43,255);graphic.raycastTarget=false;graphic.preserveAspect=true;
            badge.name="Notification Badge";badge.SetActive(false);return badge;
        }
        private static void ApplyConfirmation(HomeScreen home)
        {
            if(home.Confirm==null)return;
            var frame=FindDeep(home.Confirm.transform,"New World Confirmation");if(frame==null)return;
            var image=frame.GetComponent<Image>();if(image!=null&&home.DialogFrame!=null){image.sprite=home.DialogFrame;image.type=UnityEngine.UI.Image.Type.Sliced;image.color=Color.white;image.raycastTarget=true;}
            var matte=FindDeep(frame,"Matte Surface");if(matte!=null){var matteImage=matte.GetComponent<Image>();if(matteImage!=null)matteImage.enabled=false;}
            var safe=home.Menu.transform.parent as RectTransform;var modal=frame.GetComponent<ModalLayout>();
            if(modal!=null){modal.SafeArea=safe;modal.ReferenceSize=new Vector2(1760,840);modal.HorizontalReserve=40;modal.TopReserve=32;modal.BottomReserve=32;}
            var panel=(RectTransform)frame;panel.sizeDelta=new Vector2(1760,840);
            var title=FindDeep(frame,"Title")?.GetComponent<Text>();
            if(title!=null){var rect=title.rectTransform;rect.anchorMin=rect.anchorMax=Vector2.one*.5f;rect.anchoredPosition=new Vector2(0,290);rect.sizeDelta=new Vector2(1580,96);title.alignment=TextAnchor.MiddleCenter;title.color=new Color32(245,238,210,255);title.fontSize=54;title.resizeTextForBestFit=true;title.resizeTextMinSize=42;title.resizeTextMaxSize=54;title.verticalOverflow=VerticalWrapMode.Truncate;title.raycastTarget=false;}
            var body=FindDeep(frame,"Message")?.GetComponent<Text>();
            if(body!=null){var rect=body.rectTransform;rect.anchorMin=rect.anchorMax=Vector2.one*.5f;rect.anchoredPosition=new Vector2(0,50);rect.sizeDelta=new Vector2(1580,250);body.alignment=TextAnchor.MiddleCenter;body.color=new Color32(245,238,210,255);body.fontSize=36;body.resizeTextForBestFit=true;body.resizeTextMinSize=28;body.resizeTextMaxSize=36;body.verticalOverflow=VerticalWrapMode.Overflow;body.horizontalOverflow=HorizontalWrapMode.Wrap;body.raycastTarget=false;}
            var cancel=FindDeep(frame,"Cancel")?.GetComponent<Button>();var start=FindDeep(frame,"Start New World")?.GetComponent<Button>();
            ApplyMenuButton(home,cancel,false,-1,-1);ApplyMenuButton(home,start,true,-1,-1);
            PlaceDialogButton(cancel,new Vector2(-292,-300),new Vector2(560,132));PlaceDialogButton(start,new Vector2(292,-300),new Vector2(640,132));
            ArrangeDialogButton(cancel,34);ArrangeDialogButton(start,36);
        }
        private static Transform FindDeep(Transform root,string name)
        {if(root==null)return null;if(root.name==name)return root;foreach(Transform child in root){var result=FindDeep(child,name);if(result!=null)return result;}return null;}
        private static void PlaceDialogButton(Button button,Vector2 position,Vector2 size)
        {if(button==null)return;var rect=(RectTransform)button.transform;rect.anchorMin=rect.anchorMax=Vector2.one*.5f;rect.pivot=Vector2.one*.5f;rect.anchoredPosition=position;rect.sizeDelta=size;}
        private static void ArrangeDialogButton(Button button,int fontSize)
        {if(button==null)return;var label=button.transform.Find("Label")?.GetComponent<Text>()??button.GetComponentInChildren<Text>(true);if(label==null)return;var rect=label.rectTransform;rect.anchorMin=Vector2.zero;rect.anchorMax=Vector2.one;rect.offsetMin=new Vector2(38,8);rect.offsetMax=new Vector2(-24,-8);label.alignment=TextAnchor.MiddleCenter;label.color=new Color32(245,238,210,255);label.fontSize=fontSize;label.resizeTextForBestFit=true;label.resizeTextMinSize=28;label.resizeTextMaxSize=fontSize;label.horizontalOverflow=HorizontalWrapMode.Overflow;label.verticalOverflow=VerticalWrapMode.Truncate;label.raycastTarget=false;}
        private static readonly Color32 Ink=new Color32(49,63,48,255);
        private static Button JournalAction(Transform parent,string name,string key,Vector2 position,Vector2 size,UnityEngine.Events.UnityAction action,bool primary)
        {
            var icon=name=="Multiplayer"?"ui_users":name=="Settings"?"ui_settings":"ui_play";
            var button=JournalUiBuilder.IconAction(parent,name,key,position,size,action,VisualArtImporter.Sprite(icon),out var label,primary);JournalStyle.Action(button,primary);label.fontSize=36;return button;
        }
        private static Button Action(Transform parent,string name,string key,Vector2 position,Vector2 size,UnityEngine.Events.UnityAction action,bool primary)
        {
            size.y=Mathf.Max(120,size.y);return JournalUiBuilder.Action(parent,name,key,position,size,action,out _,primary);
        }
    }
}
