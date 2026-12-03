using System;
using System.Globalization;
using System.IO;
using UnityEngine;
using UnityEngine.UI;
namespace Wildfolk
{
    public enum FrontendPage { Home,Settings,Multiplayer,ConfirmNew }
    public sealed class HomeScreen : MonoBehaviour
    {
        public SaveGameRules Rules;
        public UserPreferences Preferences;
        public GameObject Menu,Settings,Multiplayer,Confirm;
        public Button ContinueButton,SingleButton,MultiplayerButton,SettingsButton,ClassButton;
        public Button ProfileButton,GemStoreButton,AchievementButton,AttendanceButton;
        public Sprite PrimaryDefault,PrimaryPressed,PrimaryDisabled;
        public Sprite SecondaryDefault,SecondarySelected,SecondaryPressed,SecondaryDisabled,DialogFrame;
        public Text SaveSummary,Status;
        public Text PlayerNameText,PlayerLevelText,GemBalanceText,GoldBalanceText;
        public GameObject AchievementBadge,AttendanceBadge;
        public FrontendPage Page {get;private set;}
        public bool CanContinue=>saved!=null;
        private SavedGame saved;
        private string statusKey;
        private int lastScreenWidth=-1,lastScreenHeight=-1;
        private void OnEnable(){L.Changed+=RefreshText;SceneFlow.HomeReady();ShowHome();}
        private void OnDisable(){L.Changed-=RefreshText;Preferences.Flush();}
        private void Update()
        {
            if(lastScreenWidth==Screen.width&&lastScreenHeight==Screen.height)return;
            lastScreenWidth=Screen.width;lastScreenHeight=Screen.height;ApplyResponsiveLayout();
        }
        public void ShowHome(){SetPage(FrontendPage.Home);RefreshSave();}
        public void OpenSettings()=>SetPage(FrontendPage.Settings);
        public void OpenMultiplayer()=>SetPage(FrontendPage.Multiplayer);
        public void SinglePlayer(){if(SceneFlow.IsTransitioning)return;if(SceneFlow.Repository.Exists)SetPage(FrontendPage.ConfirmNew);else BeginNew();}
        public void BeginNew(){Preferences.Flush();SceneFlow.NewGame();}
        public void TryContinue()
        {
            if(SceneFlow.IsTransitioning)return;RefreshSave();if(saved==null)return;
            Preferences.Flush();SceneFlow.Continue(saved,SceneFlow.Repository);
        }
        public void RefreshSave()
        {
            saved=null;statusKey=null;
            if(SceneFlow.Repository.Exists)
            {
                try{saved=SceneFlow.Repository.Read(Rules.Validate);}
                catch(Exception error)when(error is InvalidDataException || error is IOException || error is ArgumentException || error is InvalidOperationException){statusKey="home.save_unavailable";}
            }
            ContinueButton.interactable=saved!=null;RefreshText();
        }
        private void SetPage(FrontendPage page)
        {Page=page;Menu.SetActive(page==FrontendPage.Home);Settings.SetActive(page==FrontendPage.Settings);Multiplayer.SetActive(page==FrontendPage.Multiplayer);Confirm.SetActive(page==FrontendPage.ConfirmNew);}
        private void RefreshText()
        {
            ContinueButton.gameObject.SetActive(saved!=null);
            SetButtonSurface(ContinueButton,true);
            SetButtonSurface(SingleButton,saved==null);
            SetButtonSurface(MultiplayerButton,false);
            SetButtonSurface(SettingsButton,false);
            SetButtonSurface(ClassButton,false);
            ProfileButton=ProfileButton??FindProfilePanelButton();
            GemStoreButton=GemStoreButton??FindMenuButton("Gem Balance");
            AchievementButton=AchievementButton??FindMenuButton("Direct Achievements");
            AttendanceButton=AttendanceButton??FindMenuButton("Direct Attendance");
            SetButtonSurface(ProfileButton,false);SetButtonSurface(GemStoreButton,false);
            SetButtonSurface(AchievementButton,false);SetButtonSurface(AttendanceButton,false);
            var label=ButtonLabel(SingleButton);var singleKey=saved==null?"home.new_action":"home.single";
            var localized=label.GetComponent<LocalizedLabel>();if(localized!=null)localized.Key=singleKey;label.text=L.Text(singleKey);
            SaveSummary.text=saved==null ? L.Text("home.no_save") : L.Format("home.saved_day",Math.Floor(saved.Elapsed/Rules.Clock.CycleSeconds)+1);
            Status.text=statusKey==null ? string.Empty : L.Text(statusKey);
            RefreshHomeHud();
            ApplyResponsiveLayout();
        }
        public void RefreshHomeHud()
        {
            var economy=GetComponent<EconomyScreen>();
            var culture=CultureInfo.GetCultureInfo(L.Language=="ko"?"ko-KR":"en-US");
            var classId=saved?.Player?.SessionClass;
            try{if(string.IsNullOrEmpty(classId))classId=ClassProfiles.Local.Selected;}catch{classId="survivor";}
            if(string.IsNullOrEmpty(classId)||!L.Has("journal.role."+classId))classId="survivor";
            if(PlayerNameText!=null)PlayerNameText.text=L.Text("journal.role."+classId);
            if(PlayerLevelText!=null)PlayerLevelText.text=L.Format("ui.hud.level",saved?.Player?.Growth?.Level??1);
            if(GemBalanceText!=null)
            {
                int? balance=economy==null?null:economy.CachedGemBalance;
                GemBalanceText.text=balance.HasValue?balance.Value.ToString("N0",culture):"—";
            }
            if(GoldBalanceText!=null)GoldBalanceText.text=saved?.Player==null?"—":saved.Player.Gold.ToString("N0",culture);
            if(AchievementBadge!=null)AchievementBadge.SetActive(economy?.HasClaimableAchievements==true);
            if(AttendanceBadge!=null)AttendanceBadge.SetActive(economy?.HasAvailableAttendance==true);
        }
        public void SetButtonSurface(Button button,bool primary,bool selected=false)
        {
            if(button==null)return;
            var cardFrame=button.transform.Find("Card Frame")?.GetComponent<Image>();
            var panelFrame=button.transform.Find("Wood Frame")?.GetComponent<Image>();
            var iconTransform=button.transform.Find("Action Icon")??button.transform.Find("Navigation Symbol");
            var icon=iconTransform!=null?iconTransform.GetComponent<Image>():null;
            var utility=button==GemStoreButton||button==AchievementButton||button==AttendanceButton;
            var surface=utility?cardFrame??panelFrame??button.GetComponent<Image>():cardFrame!=null&&cardFrame.enabled?cardFrame:panelFrame??icon??button.GetComponent<Image>();if(surface==null)return;
            var hero=button==ContinueButton||button==SingleButton||button==MultiplayerButton;
            if(utility&&cardFrame!=null)cardFrame.enabled=true;
            if(!utility&&(surface==cardFrame||surface==panelFrame))surface.type=Image.Type.Sliced;
            surface.raycastTarget=true;surface.color=Color.white;
            var normal=hero?PrimaryDefault:SecondaryDefault;
            if(cardFrame!=null&&surface==cardFrame&&normal!=null)surface.sprite=normal;
            button.targetGraphic=surface;button.transition=Selectable.Transition.ColorTint;
            var colors=button.colors;colors.normalColor=Color.white;colors.highlightedColor=new Color(1.14f,1.08f,.88f,1);
            colors.selectedColor=new Color(1.08f,1.02f,.82f,1);colors.pressedColor=new Color(.78f,.61f,.39f,1);colors.disabledColor=new Color(.34f,.33f,.30f,1);
            colors.colorMultiplier=1;colors.fadeDuration=.08f;button.colors=colors;
            var cardArt=(button.transform.Find("Card Art")??button.transform.Find("Card Art Mask/Card Art"))?.GetComponent<RawImage>();
            if(cardArt!=null)
            {
                cardArt.gameObject.SetActive(hero);
                if(!hero)return;
                var index=button==ContinueButton?0:button==SingleButton?1:button==MultiplayerButton?2:
                    button==GemStoreButton?0:button==AttendanceButton?2:1;
                var rect=(RectTransform)button.transform;var size=rect.rect.size;
                var ratio=size.y>0?size.x/size.y:1f;var height=ratio>1?Mathf.Clamp01(1f/ratio):1f;
                var center=index==0?.30f:index==1?.43f:.50f;var y=Mathf.Clamp(center-height*.5f,0,1-height);
                cardArt.uvRect=new Rect(index/3f,y,1f/3f,height);
            }
        }
        public void RefreshMenuLayout(){Canvas.ForceUpdateCanvases();lastScreenWidth=-1;lastScreenHeight=-1;ApplyResponsiveLayout();}
        private Button FindMenuButton(string name)
        {
            if(Menu==null)return null;
            var t=Menu.transform.Find("Field Journal/"+name)??Menu.transform.Find("Camp Records/"+name);
            return t==null?null:t.GetComponent<Button>();
        }
        private Button FindProfilePanelButton()
        {return Menu==null?null:Menu.transform.Find("Home Status HUD/Survivor Panel")?.GetComponent<Button>();}
        private static Text ButtonLabel(Button button)
        {if(button==null)return null;var label=button.transform.Find("Label");return label!=null?label.GetComponent<Text>():button.GetComponentInChildren<Text>(true);}
        private void ApplyResponsiveLayout()
        {
            if(Menu==null||ContinueButton==null||SingleButton==null||MultiplayerButton==null)return;
            var action=Menu.transform.Find("Field Journal") as RectTransform;
            if(action==null)return;
            var records=Menu.transform.Find("Camp Records") as RectTransform;
            var compact=Screen.width<1000;
            // Give the action column enough vertical room for the primary title at mobile landscape sizes.
            // Its top edge stays aligned below the status HUD while the extra height is taken from unused space below.
            SetBounds(action,new Vector2(.465f,.04f),new Vector2(.985f,.82f));
            if(records!=null)
            {
                SetBounds(records,new Vector2(.035f,.035f),new Vector2(.435f,.27f));
                var signboard=records.GetComponent<Image>();
                if(signboard!=null){signboard.enabled=false;signboard.raycastTarget=false;signboard.color=Color.clear;}
            }
            var brand=Menu.transform.Find("Lowfire") as RectTransform;
            if(brand!=null)SetBounds(brand,new Vector2(.025f,.665f),new Vector2(.405f,.935f));
            var hud=Menu.transform.Find("Home Status HUD") as RectTransform;
            if(hud!=null)SetBounds(hud,new Vector2(.455f,compact?.80f:.84f),new Vector2(.985f,.98f));
            Canvas.ForceUpdateCanvases();
            SetHudRow(PlayerNameText,new Vector2(.31f,.50f),new Vector2(.97f,.83f));
            SetHudRow(PlayerLevelText,new Vector2(.31f,.17f),new Vector2(.97f,.47f));
            SetHudFont(PlayerNameText,compact?40:36);SetHudFont(PlayerLevelText,compact?34:30);
            SetHudFont(GemBalanceText,compact?36:32);SetHudFont(GoldBalanceText,compact?36:32);
            var title=action.Find("Menu Title");if(title!=null)title.gameObject.SetActive(false);
            if(Status!=null)
            {
                var rect=Status.rectTransform;rect.anchorMin=new Vector2(.04f,.295f);rect.anchorMax=new Vector2(.96f,.35f);rect.offsetMin=rect.offsetMax=Vector2.zero;
                Status.alignment=TextAnchor.MiddleCenter;Status.fontSize=compact?32:24;Status.resizeTextForBestFit=true;
                Status.resizeTextMinSize=compact?26:20;Status.resizeTextMaxSize=compact?32:24;
            }
            var primary=CanContinue?ContinueButton:SingleButton;
            SetBounds((RectTransform)primary.transform,new Vector2(.015f,.61f),new Vector2(.985f,.97f));
            Canvas.ForceUpdateCanvases();
            ArrangePrimaryButton(primary,((RectTransform)primary.transform).rect.width,compact?92:104,compact?64:68);
            SetPrimaryDetailPlaque(ContinueButton,primary==ContinueButton);
            SetPrimaryDetailPlaque(SingleButton,primary==SingleButton);
            if(CanContinue)
            {
                SetBounds((RectTransform)SingleButton.transform,new Vector2(.015f,.39f),new Vector2(.985f,.59f));
                SetBounds((RectTransform)MultiplayerButton.transform,new Vector2(.015f,.16f),new Vector2(.985f,.36f));
                Canvas.ForceUpdateCanvases();
                ArrangeStackedButton(SingleButton,compact?60:86,compact?48:44);
                ArrangeStackedButton(MultiplayerButton,compact?60:86,compact?48:44);
            }
            else
            {
                SetBounds((RectTransform)MultiplayerButton.transform,new Vector2(.015f,.39f),new Vector2(.985f,.59f));
                Canvas.ForceUpdateCanvases();
                ArrangeStackedButton(MultiplayerButton,compact?60:86,compact?48:44);
            }
            var classButton=ClassButton;
            ProfileButton=ProfileButton??FindProfilePanelButton();
            var utilityMinY=CanContinue?.005f:.16f;var utilityMaxY=CanContinue?.14f:.36f;
            if(classButton!=null)SetBounds((RectTransform)classButton.transform,new Vector2(.055f,utilityMinY),new Vector2(.485f,utilityMaxY));
            if(SettingsButton!=null)SetBounds((RectTransform)SettingsButton.transform,new Vector2(.515f,utilityMinY),new Vector2(.945f,utilityMaxY));
            Canvas.ForceUpdateCanvases();
            ArrangeButton(classButton,classButton==null?0:((RectTransform)classButton.transform).rect.width,compact?78:82,compact?42:38);
            ArrangeButton(SettingsButton,SettingsButton==null?0:((RectTransform)SettingsButton.transform).rect.width,compact?78:82,compact?42:38);
            var store=GemStoreButton??FindMenuButton("Gem Balance");GemStoreButton=store;
            var achievements=AchievementButton??FindMenuButton("Direct Achievements");AchievementButton=achievements;
            var attendance=AttendanceButton??FindMenuButton("Direct Attendance");AttendanceButton=attendance;
            if(records!=null)
            {
                var gap=compact?12:20;var inset=compact?12:24;var width=(records.rect.width-inset*2-gap*2)/3f;var height=records.rect.height*.92f;
                Place(store,-width-gap,0,width,height);Place(achievements,0,0,width,height);Place(attendance,width+gap,0,width,height);
                ArrangeFooterButton(store,width,height,compact?58:72,compact?40:36);
                ArrangeFooterButton(achievements,width,height,compact?58:72,compact?40:36);
                ArrangeFooterButton(attendance,width,height,compact?58:72,compact?40:36);
                PlaceBadge(AchievementBadge,achievements);PlaceBadge(AttendanceBadge,attendance);
            }
            SetButtonSurface(ContinueButton,true);SetButtonSurface(SingleButton,!CanContinue);SetButtonSurface(MultiplayerButton,false);
            SetButtonSurface(ClassButton,false);SetButtonSurface(SettingsButton,false);SetButtonSurface(ProfileButton,false);
            SetButtonSurface(store,false);SetButtonSurface(achievements,false);SetButtonSurface(attendance,false);
        }
        private static void SetBounds(RectTransform rect,Vector2 min,Vector2 max)
        {if(rect==null)return;rect.anchorMin=min;rect.anchorMax=max;rect.offsetMin=rect.offsetMax=Vector2.zero;rect.pivot=Vector2.one*.5f;}
        private static void SetHudFont(Text label,int size)
        {if(label==null)return;label.fontSize=size;label.resizeTextForBestFit=true;label.resizeTextMinSize=Mathf.Max(18,size-7);label.resizeTextMaxSize=size;}
        private static void SetHudRow(Text label,Vector2 min,Vector2 max)
        {if(label==null)return;var rect=label.rectTransform;rect.anchorMin=min;rect.anchorMax=max;rect.offsetMin=rect.offsetMax=Vector2.zero;}
        private static void PlaceBadge(GameObject badge,Button owner)
        {if(badge==null||owner==null)return;var rect=badge.GetComponent<RectTransform>();rect.anchorMin=rect.anchorMax=new Vector2(.88f,.89f);rect.pivot=Vector2.one*.5f;rect.anchoredPosition=Vector2.zero;rect.sizeDelta=Vector2.one*26;badge.transform.SetAsLastSibling();}
        private static void SetPrimaryDetailPlaque(Button button,bool visible)
        {var plaque=button?.transform.Find("Action Detail Plaque");if(plaque!=null)plaque.gameObject.SetActive(visible);}
        private static void Place(Selectable item,float x,float y,float width,float height)
        {if(item!=null)Place((RectTransform)item.transform,x,y,width,height);}
        private static void Place(RectTransform rect,float x,float y,float width,float height)
        {if(rect==null)return;rect.anchorMin=rect.anchorMax=Vector2.one*.5f;rect.pivot=Vector2.one*.5f;rect.anchoredPosition=new Vector2(x,y);rect.sizeDelta=new Vector2(width,height);}
        private static void ArrangeButton(Button button,float width,float iconSize,int fontSize)
        {
            if(button==null)return;
            var height=((RectTransform)button.transform).rect.height;
            iconSize=Mathf.Min(iconSize,height*.76f,width*.28f);
            var icon=button.transform.Find("Action Icon")??button.transform.Find("Navigation Symbol");
            if(icon!=null)
            {
                var iconRect=icon as RectTransform;if(iconRect!=null){iconRect.anchorMin=iconRect.anchorMax=Vector2.one*.5f;iconRect.pivot=Vector2.one*.5f;iconRect.anchoredPosition=new Vector2(-width*.5f+iconSize*.5f+16,0);iconRect.sizeDelta=Vector2.one*iconSize;}
                var image=icon.GetComponent<Image>();if(image!=null){image.preserveAspect=true;image.raycastTarget=false;image.color=new Color32(244,238,211,255);}
            }
            var label=ButtonLabel(button);if(label==null)return;
            var rect=label.rectTransform;rect.anchorMin=Vector2.zero;rect.anchorMax=Vector2.one;rect.pivot=Vector2.one*.5f;
            rect.offsetMin=new Vector2(iconSize+30,4);rect.offsetMax=new Vector2(-12,-4);
            label.alignment=TextAnchor.MiddleLeft;label.color=new Color32(255,244,215,255);label.fontSize=fontSize;
            label.resizeTextForBestFit=true;label.resizeTextMinSize=Mathf.Max(20,fontSize-6);label.resizeTextMaxSize=fontSize;
            label.horizontalOverflow=HorizontalWrapMode.Wrap;label.verticalOverflow=VerticalWrapMode.Truncate;label.raycastTarget=false;
        }
        private static void ArrangeStackedButton(Button button,float iconSize,int fontSize)
        {
            if(button==null)return;
            var buttonRect=(RectTransform)button.transform;
            var width=buttonRect.rect.width;
            var height=buttonRect.rect.height;
            iconSize=Mathf.Min(iconSize,height*.70f,width*.18f);
            var icon=button.transform.Find("Action Icon")??button.transform.Find("Navigation Symbol");
            var label=ButtonLabel(button);if(label==null)return;
            label.color=new Color32(255,244,215,255);label.fontSize=fontSize;label.resizeTextForBestFit=true;
            label.resizeTextMinSize=Mathf.Max(22,fontSize-5);label.resizeTextMaxSize=fontSize;label.fontStyle=FontStyle.Bold;label.horizontalOverflow=HorizontalWrapMode.Wrap;label.verticalOverflow=VerticalWrapMode.Truncate;label.raycastTarget=false;
            Canvas.ForceUpdateCanvases();
            var gap=Mathf.Clamp(fontSize*.30f,14,22);
            var textWidth=Mathf.Min(label.preferredWidth+8,width*.62f);
            textWidth=Mathf.Max(fontSize*2.2f,textWidth);
            if(textWidth+iconSize+gap>width*.88f)textWidth=Mathf.Max(96,width*.88f-iconSize-gap);
            if(icon!=null)
            {
                var iconRect=icon as RectTransform;if(iconRect!=null){iconRect.anchorMin=iconRect.anchorMax=new Vector2(.5f,.5f);iconRect.pivot=Vector2.one*.5f;iconRect.anchoredPosition=new Vector2(-(textWidth+gap)*.5f,0);iconRect.sizeDelta=Vector2.one*iconSize;}
                var image=icon.GetComponent<Image>();if(image!=null){image.preserveAspect=true;image.raycastTarget=false;image.color=Color.white;}
            }
            var rectLabel=label.rectTransform;rectLabel.anchorMin=rectLabel.anchorMax=new Vector2(.5f,.5f);rectLabel.pivot=Vector2.one*.5f;
            rectLabel.anchoredPosition=new Vector2((iconSize+gap)*.5f,0);rectLabel.sizeDelta=new Vector2(textWidth,Mathf.Min(height*.76f,fontSize*1.7f));
            label.alignment=TextAnchor.MiddleLeft;
        }
        private void ArrangePrimaryButton(Button button,float width,float iconSize,int fontSize)
        {
            if(button==null)return;
            var buttonRect=(RectTransform)button.transform;
            var height=buttonRect.rect.height;
            iconSize=Mathf.Min(iconSize,height*.66f,width*.16f);
            var icon=button.transform.Find("Action Icon")??button.transform.Find("Navigation Symbol");
            if(icon!=null)
            {
                var iconRect=icon as RectTransform;if(iconRect!=null){iconRect.anchorMin=iconRect.anchorMax=Vector2.one*.5f;iconRect.pivot=Vector2.one*.5f;iconRect.anchoredPosition=new Vector2(-width*.5f+iconSize*.5f+18,0);iconRect.sizeDelta=Vector2.one*iconSize;}
                var image=icon.GetComponent<Image>();if(image!=null){image.preserveAspect=true;image.raycastTarget=false;image.color=new Color32(244,238,211,255);}
            }
            var label=ButtonLabel(button);if(label!=null)
            {
                var rect=label.rectTransform;rect.anchorMin=new Vector2(0,.50f);rect.anchorMax=new Vector2(1,.97f);rect.offsetMin=new Vector2(iconSize+28,0);rect.offsetMax=new Vector2(-16,0);
                label.alignment=TextAnchor.MiddleCenter;label.color=new Color32(255,244,215,255);label.fontSize=fontSize;label.fontStyle=FontStyle.Bold;
                label.resizeTextForBestFit=false;
                label.horizontalOverflow=HorizontalWrapMode.Wrap;label.verticalOverflow=VerticalWrapMode.Truncate;label.raycastTarget=false;
                ApplyTextDepth(label,1.5f,2f);
                label.transform.SetAsLastSibling();
            }
            if(SaveSummary!=null)
            {
                if(SaveSummary.transform.parent!=button.transform)SaveSummary.transform.SetParent(button.transform,false);
                var rect=SaveSummary.rectTransform;rect.anchorMin=new Vector2(0,.25f);rect.anchorMax=new Vector2(1,.48f);rect.offsetMin=new Vector2(iconSize+28,0);rect.offsetMax=new Vector2(-16,0);
                SaveSummary.fontSize=fontSize>40?34:32;SaveSummary.fontStyle=FontStyle.Bold;SaveSummary.resizeTextForBestFit=false;
                SaveSummary.alignment=TextAnchor.MiddleCenter;SaveSummary.horizontalOverflow=HorizontalWrapMode.Wrap;SaveSummary.verticalOverflow=VerticalWrapMode.Truncate;SaveSummary.raycastTarget=false;
                ApplyTextDepth(SaveSummary,1.2f,1.8f);
                SaveSummary.transform.SetAsLastSibling();
            }
            var plaque=button.transform.Find("Action Detail Plaque") as RectTransform;
            if(plaque!=null)
            {
                var left=Mathf.Clamp01((iconSize+19f)/Mathf.Max(1,width));
                plaque.anchorMin=new Vector2(left,.22f);plaque.anchorMax=new Vector2(.96f,.51f);plaque.offsetMin=plaque.offsetMax=Vector2.zero;
                plaque.SetSiblingIndex(Mathf.Min(2,button.transform.childCount-1));
            }
        }
        private static void ApplyTextDepth(Text text,float outlineSize,float shadowSize)
        {
            if(text==null)return;
            var outline=text.GetComponent<Outline>()??text.gameObject.AddComponent<Outline>();
            outline.effectColor=new Color(.08f,.045f,.025f,.96f);outline.effectDistance=new Vector2(outlineSize,-outlineSize);outline.useGraphicAlpha=true;
            var shadow=text.GetComponent<Shadow>()??text.gameObject.AddComponent<Shadow>();
            shadow.effectColor=new Color(.08f,.045f,.025f,.82f);shadow.effectDistance=new Vector2(0,-shadowSize);shadow.useGraphicAlpha=true;
        }
        private static void ArrangeFooterButton(Button button,float width,float height,float iconSize,int fontSize)
        {
            if(button==null)return;
            iconSize=Mathf.Min(iconSize,Mathf.Min(height*.56f,width*.48f));
            var icon=button.transform.Find("Action Icon")??button.transform.Find("Navigation Symbol");
            if(icon!=null)
            {
                var iconRect=icon as RectTransform;if(iconRect!=null){iconRect.anchorMin=iconRect.anchorMax=new Vector2(.5f,.72f);iconRect.pivot=Vector2.one*.5f;iconRect.anchoredPosition=Vector2.zero;iconRect.sizeDelta=Vector2.one*iconSize;}
                var image=icon.GetComponent<Image>();if(image!=null){image.preserveAspect=true;image.raycastTarget=false;image.color=new Color32(244,238,211,255);}
            }
            var label=ButtonLabel(button);if(label==null)return;
            var rect=label.rectTransform;rect.anchorMin=new Vector2(.04f,.06f);rect.anchorMax=new Vector2(.96f,.42f);rect.offsetMin=new Vector2(2,0);rect.offsetMax=new Vector2(-2,0);
            label.alignment=TextAnchor.MiddleCenter;label.color=new Color32(255,244,215,255);label.fontSize=fontSize;label.fontStyle=FontStyle.Bold;
            label.resizeTextForBestFit=true;label.resizeTextMinSize=fontSize-6;label.resizeTextMaxSize=fontSize;
            label.horizontalOverflow=HorizontalWrapMode.Wrap;label.verticalOverflow=VerticalWrapMode.Truncate;label.raycastTarget=false;
            ApplyTextDepth(label,1.1f,1.5f);
        }
    }
}
