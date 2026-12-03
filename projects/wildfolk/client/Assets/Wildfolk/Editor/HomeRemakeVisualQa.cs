using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Security.Cryptography;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using Object=UnityEngine.Object;

namespace Wildfolk.Editor
{
    [InitializeOnLoad]
    public static class HomeRemakeVisualQa
    {
        private const string ActiveKey="Lowfire.HomeRemakeVisualQa.Active";
        private const string FinishingKey="Lowfire.HomeRemakeVisualQa.Finishing";
        private const string ExitKey="Lowfire.HomeRemakeVisualQa.ExitCode";
        private const string PreviousProfileKey="Lowfire.HomeRemakeVisualQa.PreviousProfile";
        private static readonly Vector2Int[] Sizes={new Vector2Int(844,390),new Vector2Int(1280,720),new Vector2Int(1920,1080)};

        static HomeRemakeVisualQa()
        {
            EditorApplication.playModeStateChanged-=PlayModeChanged;
            EditorApplication.playModeStateChanged+=PlayModeChanged;
        }

        public static void Run()
        {
            if(EditorApplication.isPlayingOrWillChangePlaymode)throw new InvalidOperationException("Visual QA requires Edit Mode.");
            var output=Environment.GetEnvironmentVariable("LOWFIRE_HOME_REMAKE_RESULTS");
            if(string.IsNullOrWhiteSpace(output))throw new InvalidOperationException("Set LOWFIRE_HOME_REMAKE_RESULTS to a new isolated output directory.");
            output=Path.GetFullPath(output);
            if(Directory.Exists(output)&&Directory.GetFileSystemEntries(output).Length>0)throw new InvalidOperationException("QA output directory must be empty: "+output);
            Directory.CreateDirectory(output);
            var profileRoot=Environment.GetEnvironmentVariable("LOWFIRE_HOME_REMAKE_PROFILE_ROOT");
            if(string.IsNullOrWhiteSpace(profileRoot))profileRoot=Path.GetTempPath();
            else{profileRoot=Path.GetFullPath(profileRoot);Directory.CreateDirectory(profileRoot);}
            var profile=Path.Combine(profileRoot,"Lowfire-Home-Remake-QA-"+Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(profile);
            UnityEditor.SessionState.SetString(PreviousProfileKey,UnityEditor.SessionState.GetString("Wildfolk.QA.Directory",""));
            UnityEditor.SessionState.SetString("Wildfolk.QA.Directory",profile);
            UnityEditor.SessionState.SetString("Lowfire.HomeRemakeVisualQa.Output",output);
            UnityEditor.SessionState.SetBool(ActiveKey,true);
            UnityEditor.SessionState.SetBool(FinishingKey,false);
            EditorSceneManager.OpenScene(FrontendSceneBuilder.ScenePath);
            VisualGameView.SetSize(Sizes[0].x,Sizes[0].y);
            Application.runInBackground=true;
            EditorApplication.isPlaying=true;
        }

        private static void PlayModeChanged(PlayModeStateChange state)
        {
            if(state==PlayModeStateChange.EnteredPlayMode&&UnityEditor.SessionState.GetBool(ActiveKey,false))
            {
                var host=new GameObject("Isolated home visual QA").AddComponent<DevelopmentCoroutineHost>();
                Object.DontDestroyOnLoad(host.gameObject);
                host.StartCoroutine(Guard(Capture()));
            }
            else if(state==PlayModeStateChange.EnteredEditMode&&UnityEditor.SessionState.GetBool(FinishingKey,false))
            {
                var exit=UnityEditor.SessionState.GetInt(ExitKey,1);
                UnityEditor.SessionState.SetBool(FinishingKey,false);
                UnityEditor.SessionState.SetString("Wildfolk.QA.Directory",UnityEditor.SessionState.GetString(PreviousProfileKey,""));
                UnityEditor.SessionState.SetString(PreviousProfileKey,"");
                SceneFlow.Repository=SaveRepository.Default();
                EditorApplication.delayCall+=()=>
                {
                    if(!string.Equals(Environment.GetEnvironmentVariable("LOWFIRE_HOME_REMAKE_KEEP_EDITOR"),"1",StringComparison.Ordinal))
                        EditorApplication.Exit(exit);
                };
            }
        }

        private static IEnumerator Guard(IEnumerator routine)
        {
            var stack=new Stack<IEnumerator>();stack.Push(routine);
            while(stack.Count>0)
            {
                bool more;object current;
                try{more=stack.Peek().MoveNext();current=more?stack.Peek().Current:null;}
                catch(Exception error)
                {
                    var output=UnityEditor.SessionState.GetString("Lowfire.HomeRemakeVisualQa.Output","");
                    if(!string.IsNullOrEmpty(output))File.WriteAllText(Path.Combine(output,"failed.txt"),error.ToString());
                    Debug.LogException(error);Finish(1);yield break;
                }
                if(!more){stack.Pop();continue;}
                if(current is IEnumerator nested)stack.Push(nested);else yield return current;
            }
            Finish(0);
        }

        private static IEnumerator Capture()
        {
            var output=UnityEditor.SessionState.GetString("Lowfire.HomeRemakeVisualQa.Output","");
            var result=new Result{Passed=false,Captures=new List<CaptureRecord>(),Checks=new List<string>()};
            var until=Time.realtimeSinceStartup+90f;
            HomeScreen home=null;
            while(Time.realtimeSinceStartup<until)
            {
                home=Object.FindFirstObjectByType<HomeScreen>();
                if(home!=null&&!SceneFlow.IsTransitioning)break;
                yield return null;
            }
            if(home==null||SceneFlow.IsTransitioning)throw new TimeoutException("Home scene did not become ready in the isolated profile.");
            if(home.CanContinue||home.ContinueButton.gameObject.activeSelf)throw new InvalidOperationException("Expected a clean no-save QA profile.");
            ValidateHomeStructure(home,result);
            result.Checks.Add("PASS no-save profile hides Continue and uses the new-world primary action");
            yield return CaptureState(home,false,output,result);
            yield return CaptureButtonFeedback(home,output,result);

            SceneManager.sceneLoaded+=DisableGameplaySimulation;
            home.BeginNew();
            WorldSaveService game=null;until=Time.realtimeSinceStartup+180f;
            while(Time.realtimeSinceStartup<until)
            {
                game=Object.FindFirstObjectByType<WorldSaveService>();
                if(game!=null&&game.World!=null&&game.World.Map!=null)break;
                yield return null;
            }
            SceneManager.sceneLoaded-=DisableGameplaySimulation;
            if(game==null||game.World==null||game.World.Map==null)throw new TimeoutException("New-world fixture did not finish generating.");
            game.AutoSaveEnabled=false;
            if(!game.Save())throw new InvalidOperationException("Isolated saved-world fixture could not be written: "+game.LastError);
            SceneFlow.Home(game.Repository);
            home=null;until=Time.realtimeSinceStartup+90f;
            while(Time.realtimeSinceStartup<until)
            {
                home=Object.FindFirstObjectByType<HomeScreen>();
                if(home!=null&&!SceneFlow.IsTransitioning&&home.CanContinue)break;
                yield return null;
            }
            if(home==null||!home.CanContinue)throw new TimeoutException("Saved-world Home state did not load from the isolated fixture.");
            if(!home.ContinueButton.gameObject.activeSelf||!home.ContinueButton.interactable)throw new InvalidOperationException("Continue was not enabled for a valid isolated saved world.");
            result.Checks.Add("PASS generated and saved a disposable world; Continue is enabled on return to Home");
            yield return CaptureState(home,true,output,result);

            result.Passed=true;
            File.WriteAllText(Path.Combine(output,"results.json"),JsonUtility.ToJson(result,true));
            Debug.Log("HOME_REMAKE_VISUAL_QA_PASS captures="+result.Captures.Count+" output="+output);
        }

        private static void DisableGameplaySimulation(Scene scene,LoadSceneMode mode)
        {
            if(scene.name!=SceneFlow.GameplayScene)return;
            var game=Object.FindFirstObjectByType<WorldSaveService>();
            if(game!=null){game.AutoSaveEnabled=false;if(game.Clock!=null)game.Clock.enabled=false;if(game.World!=null&&game.World.Animals!=null)game.World.Animals.enabled=false;}
            var motor=Object.FindFirstObjectByType<PlayerMotor>();if(motor!=null)motor.enabled=false;
            var goblins=Object.FindFirstObjectByType<GoblinSpawner>();if(goblins!=null)goblins.enabled=false;
            var zombies=Object.FindFirstObjectByType<ZombieSpawner>();if(zombies!=null)zombies.enabled=false;
            var survival=Object.FindFirstObjectByType<PlayerSurvival>();if(survival!=null)survival.enabled=false;
        }

        private static IEnumerator CaptureState(HomeScreen home,bool saved,string output,Result result)
        {
            var locales=new[]{"ko","en"};
            foreach(var locale in locales)
            foreach(var size in Sizes)
            {
                L.SetLanguage(locale);
                VisualGameView.SetSize(size.x,size.y);
                for(var frame=0;frame<8;frame++)yield return null;
                Canvas.ForceUpdateCanvases();yield return new WaitForEndOfFrame();
                ValidateHomeLayout(home,locale,size);
                if(!saved&&locale=="ko"&&size==Sizes[0])DumpPrimaryText(home);
                if(Screen.width!=size.x||Screen.height!=size.y)
                    throw new InvalidOperationException("Game View size mismatch; expected "+size.x+"x"+size.y+" but rendered "+Screen.width+"x"+Screen.height+".");
                if(home.SingleButton.GetComponentInChildren<LocalizedLabel>(true)==null)
                    throw new InvalidOperationException("Localized Single Player label is missing.");
                var path=Path.Combine(output,(saved?"saved":"no-save")+"-"+locale+"-"+size.x+"x"+size.y+".png");
                ScreenCapture.CaptureScreenshot(path);
                var wait=Time.realtimeSinceStartup+30f;
                while(!File.Exists(path)&&Time.realtimeSinceStartup<wait)yield return null;
                if(!File.Exists(path))throw new TimeoutException("Game View capture was not written: "+path);
                yield return null;
                var texture=new Texture2D(2,2,TextureFormat.RGBA32,false);
                var valid=ImageConversion.LoadImage(texture,File.ReadAllBytes(path));
                var width=texture.width;var height=texture.height;Object.Destroy(texture);
                if(!valid||width!=size.x||height!=size.y)throw new InvalidDataException("Capture pixel dimensions mismatch for "+path+": "+width+"x"+height);
                using(var sha=SHA256.Create())
                {
                    using(var stream=File.OpenRead(path))
                        result.Captures.Add(new CaptureRecord{State=saved?"saved":"no-save",Locale=locale,Width=width,Height=height,
                            File=Path.GetFileName(path),Sha256=BitConverter.ToString(sha.ComputeHash(stream)).Replace("-","").ToLowerInvariant()});
                }
                Debug.Log("HOME_REMAKE_CAPTURE "+Path.GetFileName(path)+" "+width+"x"+height);
                for(var frame=0;frame<5;frame++)yield return null;
            }
        }

        private static IEnumerator CaptureButtonFeedback(HomeScreen home,string output,Result result)
        {
            L.SetLanguage("ko");
            VisualGameView.SetSize(844,390);
            for(var frame=0;frame<8;frame++)yield return null;
            yield return CaptureButtonFeedback(home.SingleButton,"pressed-ko-844x390.png",false,output,result);
            yield return CaptureButtonFeedback(home.ClassButton,"disabled-ko-844x390.png",true,output,result);
            home.SingleButton.targetGraphic.color=home.SingleButton.colors.normalColor;
            home.ClassButton.interactable=true;
            Canvas.ForceUpdateCanvases();
        }

        private static IEnumerator CaptureButtonFeedback(Button button,string file,bool disabled,string output,Result result)
        {
            if(button==null||button.targetGraphic==null)throw new InvalidOperationException("Cannot capture missing button feedback target: "+file);
            if(disabled)button.interactable=false;
            else button.targetGraphic.color=button.colors.pressedColor*button.colors.colorMultiplier;
            if(disabled)yield return new WaitForSecondsRealtime(button.colors.fadeDuration+.03f);
            else for(var frame=0;frame<2;frame++)yield return null;
            Canvas.ForceUpdateCanvases();yield return new WaitForEndOfFrame();
            var path=Path.Combine(output,file);ScreenCapture.CaptureScreenshot(path);
            var until=Time.realtimeSinceStartup+30f;
            while(!File.Exists(path)&&Time.realtimeSinceStartup<until)yield return null;
            if(!File.Exists(path))throw new TimeoutException("Button feedback capture was not written: "+path);
            yield return null;
            var texture=new Texture2D(2,2,TextureFormat.RGBA32,false);
            var valid=ImageConversion.LoadImage(texture,File.ReadAllBytes(path));var width=texture.width;var height=texture.height;Object.Destroy(texture);
            if(!valid||width!=844||height!=390)throw new InvalidDataException("Button feedback capture is not 844x390: "+file+" "+width+"x"+height);
            using(var sha=SHA256.Create())
            using(var stream=File.OpenRead(path))
                result.Captures.Add(new CaptureRecord{State=disabled?"disabled":"pressed",Locale="ko",Width=width,Height=height,File=file,
                    Sha256=BitConverter.ToString(sha.ComputeHash(stream)).Replace("-","").ToLowerInvariant()});
            if(disabled)button.interactable=true;
            else button.targetGraphic.color=button.colors.normalColor;
            for(var frame=0;frame<2;frame++)yield return null;
            Debug.Log("HOME_REMAKE_BUTTON_STATE_CAPTURE "+file+" "+width+"x"+height);
        }

        private static void ValidateHomeStructure(HomeScreen home,Result result)
        {
            var profile=home.Menu.transform.Find("Home Status HUD/Survivor Panel");
            if(profile==null||home.ProfileButton!=profile.GetComponent<Button>())throw new InvalidOperationException("The entire top profile panel is not connected to its Button.");
            var legacy=home.Menu.transform.Find("Field Journal/Account Entry");
            if(legacy!=null&&legacy.gameObject.activeSelf)throw new InvalidOperationException("The duplicate footer profile button is still visible.");
            if(home.ProfileButton.onClick.GetPersistentEventCount()==0)throw new InvalidOperationException("The top profile panel has no persistent route to the existing profile view.");
            var frame=profile.Find("Wood Frame")?.GetComponent<Image>();
            if(frame==null||home.ProfileButton.targetGraphic!=frame)throw new InvalidOperationException("Profile panel press feedback is not bound to its visible frame.");
            foreach(var name in new[]{"Survivor Panel","Gem Balance Panel","Gold Balance Panel"})
            {
                var panel=home.Menu.transform.Find("Home Status HUD/"+name);var interior=panel?.Find("Panel Interior Mask");
                if(interior==null||interior.GetComponent<Mask>()==null||interior.GetComponent<Image>()?.sprite==null||interior.Find("Panel Interior Fill")?.GetComponent<Image>()==null)
                    throw new InvalidOperationException("A Home HUD interior fill is not clipped to its frame: "+name);
            }
            foreach(var button in new[]{home.ClassButton,home.SettingsButton})
            {
                var interior=button.transform.Find("Button Interior Mask");
                if(interior==null||interior.GetComponent<Mask>()==null||interior.GetComponent<Image>()?.sprite==null||interior.Find("Card Shade")?.GetComponent<Image>()==null)
                    throw new InvalidOperationException("A navigation button fill is not clipped to its frame: "+button.name);
            }
            var heroButtons=new[]{home.ContinueButton,home.SingleButton,home.MultiplayerButton};
            foreach(var button in heroButtons)
            {
                var mask=button.transform.Find("Card Art Mask");var maskImage=mask?.GetComponent<Image>();var stencil=mask?.GetComponent<Mask>();
                var art=mask?.Find("Card Art")?.GetComponent<RawImage>();
                if(maskImage==null||maskImage.sprite==null||stencil==null||stencil.showMaskGraphic||art==null||art.transform.parent!=mask)
                    throw new InvalidOperationException("A primary play card is missing its contour mask: "+button.name);
            }
            var recordsBoard=home.Menu.transform.Find("Camp Records")?.GetComponent<Image>();
            if(recordsBoard!=null&&recordsBoard.enabled)
                throw new InvalidOperationException("The footer still uses a single shared signboard instead of independent menu buttons.");
            foreach(var button in new[]{home.GemStoreButton,home.AchievementButton,home.AttendanceButton})
            {
                if(button==null)throw new InvalidOperationException("A Home footer action is missing.");
                var frameImage=button.transform.Find("Card Frame")?.GetComponent<Image>();
                var icon=(button.transform.Find("Action Icon")??button.transform.Find("Navigation Symbol"))?.GetComponent<Image>();
                var label=button.transform.Find("Label")?.GetComponent<Text>();
                if(frameImage==null||!frameImage.enabled||frameImage.sprite!=home.SecondaryDefault||!frameImage.raycastTarget||icon==null||label==null||button.targetGraphic!=frameImage)
                    throw new InvalidOperationException("A footer action is missing its independent framed hit target, icon, or label: "+button.name);
            }
            foreach(var button in new[]{home.ContinueButton,home.SingleButton})
            {
                var plaque=button.transform.Find("Action Detail Plaque");
                var mask=plaque?.Find("Detail Plaque Interior");
                var maskImage=mask?.GetComponent<Image>();
                if(plaque?.GetComponent<Image>()?.sprite!=home.PrimaryDefault||mask?.GetComponent<Mask>()==null||maskImage==null||maskImage.sprite==null||!maskImage.sprite.name.Contains("button_mask")||mask.Find("Detail Plaque Fill")?.GetComponent<Image>()==null)
                    throw new InvalidOperationException("A primary action is missing the framed, clipped detail plaque: "+button.name);
            }
            if(home.SaveSummary.GetComponent<Outline>()==null||home.SaveSummary.GetComponent<Shadow>()==null)
                throw new InvalidOperationException("The play-card detail line is missing independent contrast treatment.");
            result.Checks.Add("PASS profile route, clipped scenic cards, framed primary detail plaque, three independent footer buttons, and button-state feedback");
        }

        private static void ValidateHomeLayout(HomeScreen home,string locale,Vector2Int size)
        {
            Canvas.ForceUpdateCanvases();
            var buttons=new[]{home.ContinueButton,home.SingleButton,home.MultiplayerButton,home.ClassButton,home.SettingsButton,home.ProfileButton,home.GemStoreButton,home.AchievementButton,home.AttendanceButton};
            var visible=new List<Button>();
            foreach(var button in buttons)
            {
                if(button==null||!button.gameObject.activeInHierarchy)continue;
                var bounds=ScreenBounds((RectTransform)button.transform);
                if(bounds.xMin<-.5f||bounds.yMin<-.5f||bounds.xMax>Screen.width+.5f||bounds.yMax>Screen.height+.5f)
                    throw new InvalidOperationException("Home button escapes the screen safe bounds at "+size.x+"x"+size.y+" "+locale+": "+button.name+" "+bounds);
                if(button.targetGraphic==null||button.transition!=Selectable.Transition.ColorTint)
                    throw new InvalidOperationException("Home button is missing shared press/disabled feedback: "+button.name);
                var colors=button.colors;
                if(colors.pressedColor==colors.normalColor||colors.disabledColor==colors.normalColor)
                    throw new InvalidOperationException("Home button press/disabled states are not visually distinct: "+button.name);
                var icon=(button.transform.Find("Action Icon")??button.transform.Find("Navigation Symbol"))?.GetComponent<Image>();
                var label=button.transform.Find("Label")?.GetComponent<Text>();
                if(label!=null&&label.isActiveAndEnabled&&label.text.Length>0)
                {
                    var visibleCharacters=label.cachedTextGenerator.characterCountVisible;
                    if(visibleCharacters<label.text.Length)
                        throw new InvalidOperationException("Rendered button label is truncated at "+size.x+"x"+size.y+" "+locale+": "+button.name+" visible="+visibleCharacters+" expected="+label.text.Length+" text='"+label.text+"'.");
                }
                if(icon!=null&&label!=null&&icon.gameObject.activeInHierarchy)
                {
                    var iconBounds=ScreenBounds(icon.rectTransform);var labelBounds=ScreenBounds(label.rectTransform);
                    if(iconBounds.Overlaps(labelBounds))
                        throw new InvalidOperationException("The button icon collides with its localized label at "+size.x+"x"+size.y+" "+locale+": "+button.name);
                    var buttonBounds=ScreenBounds((RectTransform)button.transform);
                    if(!Contains(buttonBounds,iconBounds,1f))
                        throw new InvalidOperationException("Button icon leaves its visible frame at "+size.x+"x"+size.y+" "+locale+": "+button.name+" button="+buttonBounds+" icon="+iconBounds);
                    if(!Contains(buttonBounds,labelBounds,1f))
                        throw new InvalidOperationException("Button label leaves its visible frame at "+size.x+"x"+size.y+" "+locale+": "+button.name+" button="+buttonBounds+" label="+labelBounds);
                }
                visible.Add(button);
            }
            for(var i=0;i<visible.Count;i++)
            for(var j=i+1;j<visible.Count;j++)
            {
                var a=ScreenBounds((RectTransform)visible[i].transform);var b=ScreenBounds((RectTransform)visible[j].transform);
                if(a.Overlaps(b))throw new InvalidOperationException("Home touch areas overlap at "+size.x+"x"+size.y+" "+locale+": "+visible[i].name+" / "+visible[j].name);
            }
            var hud=home.Menu.transform.Find("Home Status HUD");
            var player=hud?.Find("Survivor Panel") as RectTransform;var gems=hud?.Find("Gem Balance Panel") as RectTransform;var gold=hud?.Find("Gold Balance Panel") as RectTransform;
            if(player==null||gems==null||gold==null||Mathf.Abs(player.rect.height-gems.rect.height)>.5f||Mathf.Abs(gems.rect.height-gold.rect.height)>.5f)
                throw new InvalidOperationException("Player and currency panels do not share a height at "+size.x+"x"+size.y+".");
            ValidateTextZone(home.PlayerNameText,.48f,.85f,"profile name",size,locale);
            ValidateTextZone(home.PlayerLevelText,.15f,.50f,"profile level",size,locale);
            var primary=home.CanContinue?home.ContinueButton:home.SingleButton;
            var actionLabel=primary.transform.Find("Label")?.GetComponent<Text>();
            ValidateTextZone(actionLabel,.48f,.98f,"primary action title",size,locale);
            ValidateTextZone(home.SaveSummary,.22f,.50f,"primary action detail",size,locale);
            var plaque=primary.transform.Find("Action Detail Plaque");
            if(plaque==null||!plaque.gameObject.activeInHierarchy)
                throw new InvalidOperationException("Primary action detail plaque is not visible at "+size.x+"x"+size.y+" "+locale+".");
            if(ScreenBounds(actionLabel.rectTransform).Overlaps(ScreenBounds(home.SaveSummary.rectTransform)))
                throw new InvalidOperationException("Primary action title and detail collide at "+size.x+"x"+size.y+" "+locale+".");
        }

        private static void ValidateTextZone(Text label,float minAnchor,float maxAnchor,string name,Vector2Int size,string locale)
        {
            if(label==null||!label.isActiveAndEnabled)
                throw new InvalidOperationException("Missing visible "+name+" at "+size.x+"x"+size.y+" "+locale+".");
            var rect=label.rectTransform;
            if(rect.anchorMin.y<minAnchor||rect.anchorMax.y>maxAnchor||rect.anchorMax.y<=rect.anchorMin.y)
                throw new InvalidOperationException(name+" escapes the measured frame-safe text band at "+size.x+"x"+size.y+" "+locale+": "+rect.anchorMin+".."+rect.anchorMax);
            if(label.preferredHeight>rect.rect.height+1f)
                throw new InvalidOperationException(name+" preferred height exceeds its rendered text area at "+size.x+"x"+size.y+" "+locale+": allocated="+rect.rect.height+" required="+label.preferredHeight+".");
            var visibleCharacters=label.cachedTextGenerator.characterCountVisible;
            if(label.text.Length>0&&visibleCharacters<label.text.Length)
                throw new InvalidOperationException(name+" is truncated at "+size.x+"x"+size.y+" "+locale+": visible="+visibleCharacters+" expected="+label.text.Length+" text='"+label.text+"'.");
        }

        private static Rect ScreenBounds(RectTransform rect)
        {
            var corners=new Vector3[4];rect.GetWorldCorners(corners);
            var min=RectTransformUtility.WorldToScreenPoint(null,corners[0]);var max=RectTransformUtility.WorldToScreenPoint(null,corners[2]);
            return Rect.MinMaxRect(Mathf.Min(min.x,max.x),Mathf.Min(min.y,max.y),Mathf.Max(min.x,max.x),Mathf.Max(min.y,max.y));
        }

        private static bool Contains(Rect outer,Rect inner,float tolerance)
        {return inner.xMin>=outer.xMin-tolerance&&inner.yMin>=outer.yMin-tolerance&&inner.xMax<=outer.xMax+tolerance&&inner.yMax<=outer.yMax+tolerance;}

        private static void DumpPrimaryText(HomeScreen home)
        {
            foreach(var label in home.SingleButton.GetComponentsInChildren<Text>(true))
            {
                var rect=label.rectTransform;var corners=new Vector3[4];rect.GetWorldCorners(corners);
                Debug.Log("HOME_TEXT name="+label.name+" parent="+label.transform.parent.name+" text="+label.text+
                    " anchors="+rect.anchorMin+".."+rect.anchorMax+" corners="+corners[0]+"/"+corners[2]+" font="+label.fontSize+" enabled="+label.enabled);
            }
        }

        private static void Finish(int exitCode)
        {
            UnityEditor.SessionState.SetBool(ActiveKey,false);
            UnityEditor.SessionState.SetInt(ExitKey,exitCode);
            UnityEditor.SessionState.SetBool(FinishingKey,true);
            EditorApplication.isPlaying=false;
        }

        [Serializable]private sealed class Result{public bool Passed;public List<CaptureRecord> Captures;public List<string> Checks;}
        [Serializable]private sealed class CaptureRecord{public string State,Locale,File,Sha256;public int Width,Height;}
    }
}
