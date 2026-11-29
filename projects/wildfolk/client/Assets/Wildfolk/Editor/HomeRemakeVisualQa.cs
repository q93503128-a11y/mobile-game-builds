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
            var profile=Path.Combine(Path.GetTempPath(),"Lowfire-Home-Remake-QA-"+Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(profile);
            UnityEditor.SessionState.SetString("Wildfolk.QA.Directory",profile);
            UnityEditor.SessionState.SetString("Lowfire.HomeRemakeVisualQa.Output",output);
            UnityEditor.SessionState.SetBool(ActiveKey,true);
            UnityEditor.SessionState.SetBool(FinishingKey,false);
            EditorSceneManager.OpenScene(FrontendSceneBuilder.ScenePath);
            VisualGameView.Show(Sizes[0].x,Sizes[0].y);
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
                EditorApplication.delayCall+=()=>EditorApplication.Exit(exit);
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
            result.Checks.Add("PASS no-save profile hides Continue and uses the new-world primary action");
            yield return CaptureState(home,false,output,result);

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
                VisualGameView.Show(size.x,size.y);
                for(var frame=0;frame<8;frame++)yield return null;
                Canvas.ForceUpdateCanvases();yield return new WaitForEndOfFrame();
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
