using System;
using System.Linq;
using UnityEngine;
using UnityEngine.UI;
namespace Wildfolk
{
    public sealed class EconomyScreen:MonoBehaviour
    {
        public GameObject HubView;public Text HubIdentity,AdStatus,AdLabel;public Button WatchAd,RetryAd,AdPrivacy;
        public HomeScreen Home;public AccountProfileScreen Profile;public GameObject AchievementView,AttendanceView;public Text Wallet,Summary,Detail,Status,AttendanceWallet,AttendanceStatus,ResetLabel,BoardTitle,ProfileSummary,AchievementEntry,AttendanceEntry,HomeEntry;
        public Button Claim,ClaimAll,Attend,AchievementRetry,AttendanceRetry;public Image[] SlotMarks;public Button[] Categories,Rows,Tabs,Slots;public Text[] CategoryLabels,RowLabels,SlotLabels;public ScrollRect FamilyScroll,DetailScroll;
        public Text DirectAchievementEntry,DirectAttendanceEntry;public Image[] RowProgress,SlotIcons;
        public int? CachedGemBalance=>service?.Snapshot==null?(int?)null:service.Snapshot.Balance;
        public bool HasClaimableAchievements=>service?.Snapshot?.Claimable==true;
        public bool HasAvailableAttendance=>service?.Snapshot?.Boards!=null&&Array.Exists(service.Snapshot.Boards,b=>b.Available);
        private EconomyService service;private int category,selection,tab,eventIndex;private bool fromProfile;private string notice;private float nextClock;
        private void Awake(){service=EconomyService.Get();}
        private Canvas journalCanvas;private Text[] journalTexts;private float journalCanvasScale=-1;
        private void OnEnable(){journalTexts=GetComponentsInChildren<Text>(true);Canvas.preWillRenderCanvases+=ReflowText;service=EconomyService.Get();service.Changed+=Refresh;RewardedAds.Get().Changed+=Refresh;L.Changed+=Refresh;Refresh();}
        private void OnDisable(){Canvas.preWillRenderCanvases-=ReflowText;if(service!=null)service.Changed-=Refresh;RewardedAds.Get().Changed-=Refresh;L.Changed-=Refresh;}
        private void ReflowText()
        {
            if(journalCanvas==null)journalCanvas=GetComponentInParent<Canvas>();if(journalCanvas==null)return;var scale=journalCanvas.scaleFactor;
            if(Mathf.Approximately(journalCanvasScale,scale))return;journalCanvasScale=scale;
            // Pixel scale can change without changing logical widths. Regenerate text once
            // before Unity's layout pass; unchanged frames do not rebuild or allocate.
            foreach(var label in journalTexts)if(label!=null){label.cachedTextGenerator.Invalidate();label.cachedTextGeneratorForLayout.Invalidate();label.SetAllDirty();}
            if(Detail!=null&&Detail.gameObject.activeInHierarchy)LayoutRebuilder.MarkLayoutForRebuild(Detail.rectTransform);
        }
        private void SelectService(){if(service==EconomyService.Get())return;service.Changed-=Refresh;service=EconomyService.Get();service.Changed+=Refresh;}
        public async void OpenAchievements(){SelectService();fromProfile=HubView!=null&&HubView.activeSelf;HubView?.SetActive(false);Profile.View.SetActive(false);Home.Menu.SetActive(false);AchievementView.SetActive(true);AttendanceView.SetActive(false);notice=null;Refresh();await service.Sync();Refresh();}
        public async void OpenAttendance(){SelectService();fromProfile=HubView!=null&&HubView.activeSelf;HubView?.SetActive(false);Profile.View.SetActive(false);Home.Menu.SetActive(false);AttendanceView.SetActive(true);AchievementView.SetActive(false);notice=null;Refresh();await service.Sync();Refresh();}
        public async void OpenHub(){SelectService();Home.Menu.SetActive(false);Profile.View.SetActive(false);AchievementView.SetActive(false);AttendanceView.SetActive(false);HubView.SetActive(true);Refresh();await service.Sync();await RewardedAds.Get().Refresh();Refresh();}
        public void CloseHub(){HubView.SetActive(false);Home.ShowHome();}
        public void OpenAccount(){HubView.SetActive(false);Profile.Open();}
        public async void WatchReward(){await RewardedAds.Get().WatchGem();Refresh();}
        public async void RetryReward(){await RewardedAds.Get().Refresh();Refresh();}
        public void AdPrivacyOptions()=>RewardedAds.Get().PrivacyOptions();
        public void Back(){AchievementView.SetActive(false);AttendanceView.SetActive(false);if(fromProfile)OpenHub();else Home.ShowHome();}
        public void Category(int i){category=i;selection=0;FamilyScroll.verticalNormalizedPosition=1;DetailScroll.verticalNormalizedPosition=1;notice=null;Refresh();}
        public void Select(int i){selection=i;notice=null;Refresh();DetailScroll.verticalNormalizedPosition=1;}
        public void Board(int i){if(i==2&&tab==2)eventIndex++;tab=i;notice=null;Refresh();}
        public async void ClaimSelected(){var f=Families();if(selection>=f.Length)return;var r=await service.Claim(f[selection].Id);notice=L.Text(r.ok?"economy.claimed":"economy.retry");Refresh();}
        public async void ClaimEverything(){var r=await service.Claim();notice=L.Text(r.ok?"economy.claimed":"economy.retry");Refresh();}
        public async void ClaimAttendance(){var b=CurrentBoard();if(b==null)return;var r=await service.Attend(b.Id);notice=L.Text(r.ok?"economy.claimed":"economy.retry");Refresh();}
        public async void Sync(){await service.Sync();if(ReviveServices.Wallet is IAsyncPremiumCurrencyWallet w)await w.Reconcile();Refresh();}
        private EconomyFamily[] Families()=>EconomyCatalog.Current.Families.Where(f=>f.Category==EconomyCatalog.Current.Categories[category]).ToArray();
        private EconomyBoard CurrentBoard(){var boards=service.Snapshot?.Boards;if(boards==null)return null;if(tab<2)return Array.Find(boards,b=>b.Id==(tab==0?"newcomer":"monthly"));var events=boards.Where(b=>b.Id!="newcomer"&&b.Id!="monthly").ToArray();return events.Length==0?null:events[eventIndex%events.Length];}
        private string Connection=>!service.Online?L.Text("economy.offline"):service.Busy?L.Text("economy.syncing"):service.JournalPending?L.Text("economy.pending_revive"):service.LastError!=null?L.Text("economy.retry"):service.PendingProgress?L.Text("economy.pending"):L.Text("economy.synced");
        private void Refresh()
        {
            if(service==null||Wallet==null)return;var s=service.Snapshot;var currency=L.Format("economy.balance",s?.Balance.ToString()??"—");Wallet.text=AttendanceWallet.text=currency;
            var prestige=s==null?L.Text("economy.no_account"):L.Format("economy.prestige",s.points,s.completed,s.total);Summary.text=prestige;Status.text=notice??Connection;AttendanceStatus.text=notice??Connection;
            if(ProfileSummary!=null){var representatives=s==null?"":string.Join(" · ",EconomyCatalog.Current.Families.Where(f=>s.Value(f.Metric)>=f.Tiers[0].Threshold).Take(3).Select(f=>L.Text(f.NameKey)));ProfileSummary.text=currency+"\n"+prestige+"\n"+representatives;}
            var dot=service.Badge?"  •":"";AchievementEntry.text=L.Text("economy.achievements")+(s?.Claimable==true?"  •":"");AttendanceEntry.text=L.Text("economy.attendance")+(s!=null&&s.Boards.Any(b=>b.Available)?"  •":"");HomeEntry.text=L.Text("meta.menu")+dot;
            DirectAchievementEntry.text=AchievementEntry.text;DirectAttendanceEntry.text=AttendanceEntry.text;
            Home?.RefreshHomeHud();
            if(HubView!=null){var account=AccountService.Get();var level=1;try{if(SceneFlow.Repository.Exists)level=SceneFlow.Repository.Read(Home.Rules.Validate).Player.Growth.Level;}catch{}HubIdentity.text=L.Format("account.character",level,ClassCatalog.Current.Find(ClassProfiles.Local.Selected).Name)+"\n"+L.Text(account.Linked?"account.google_connected":"account.google_disconnected")+" · "+L.Text(account.Profile?.AlphaRecorded==true?"account.alpha_recorded":"account.alpha_none");var ads=RewardedAds.Get();AdLabel.text=L.Format("ads.watch_gem",ads.State?.GemPerRewardedAd??1);WatchAd.interactable=ads.CanGem;RetryAd.gameObject.SetActive(account.CloudAvailable&&account.Linked);RetryAd.interactable=!ads.Busy&&account.CloudAvailable&&account.Linked;AdPrivacy.gameObject.SetActive(ads.PrivacyOptionsRequired);var adKey=ads.Busy?"ads.wait":ads.LastError=="ad_cancelled"?"ads.cancelled":ads.Pending?"ads.pending":!account.Linked||!account.CloudAvailable?"ads.account":ads.State?.Remaining==0?"ads.limit":ads.CanGem?"ads.optional":"ads.unavailable";var dailyAds=ads.State==null?0:ads.State.DailyRewardedGemLimit/ads.State.GemPerRewardedAd;AdStatus.text=adKey=="ads.optional"?L.Format(adKey,ads.State.Remaining,dailyAds):adKey=="ads.limit"?L.Format(adKey,dailyAds):L.Text(adKey);}
            var fs=Families();FamilyScroll.content.sizeDelta=new Vector2(700,fs.Length*132);selection=Mathf.Clamp(selection,0,fs.Length-1);
            for(var i=0;i<Categories.Length;i++){CategoryLabels[i].text=L.Text("economy.category."+EconomyCatalog.Current.Categories[i]);CategoryLabels[i].fontStyle=i==category?FontStyle.Bold:FontStyle.Normal;Categories[i].image.color=i==category?JournalStyle.Learned:Color.white;}
            for(var i=0;i<Rows.Length;i++){var on=i<fs.Length;Rows[i].gameObject.SetActive(on);if(!on)continue;var f=fs[i];var value=s?.Value(f.Metric)??0;var completed=f.Tiers.Count(t=>value>=t.Threshold);var next=f.Tiers.FirstOrDefault(t=>value<t.Threshold);RowLabels[i].text=L.Text(f.NameKey)+" · "+completed+"/"+f.Tiers.Length+"\n"+(next==null?L.Format("economy.tier",completed,f.Tiers.Length):L.Format("meta.next",Math.Min(value,next.Threshold),next.Threshold,next.GemReward))+(s!=null&&f.Tiers.Where((t,j)=>value>=t.Threshold&&!s.Claimed.Contains(f.Id+":"+j)).Any()?"  •":"");RowLabels[i].fontStyle=i==selection?FontStyle.Bold:FontStyle.Normal;}
            if(fs.Length>0){var f=fs[selection];var value=s?.Value(f.Metric)??0;Detail.text=L.Text(f.NameKey)+"\n"+L.Text(f.DescriptionKey)+"\n\n"+string.Join("\n",f.Tiers.Select((t,i)=>L.Format("economy.tier_detail",Math.Min(value,t.Threshold),t.Threshold,t.GemReward,t.AchievementPoints,L.Text(s?.Claimed.Contains(f.Id+":"+i)==true?"economy.received":value>=t.Threshold?"economy.complete":"economy.progress"))));Claim.interactable=service.Online&&!service.Busy&&s!=null&&f.Tiers.Where((t,i)=>value>=t.Threshold&&!s.Claimed.Contains(f.Id+":"+i)).Any();}
            var retry=service.Online&&!service.Busy&&service.LastError!=null;
            if(AchievementRetry!=null)AchievementRetry.gameObject.SetActive(retry);if(AttendanceRetry!=null)AttendanceRetry.gameObject.SetActive(retry);
            ClaimAll.interactable=service.Online&&!service.Busy&&s?.Claimable==true;
            for(var i=0;i<fs.Length&&i<RowProgress.Length;i++){var f=fs[i];var target=f.Tiers.FirstOrDefault(t=>(s?.Value(f.Metric)??0)<t.Threshold)??f.Tiers[f.Tiers.Length-1];RowProgress[i].fillAmount=Mathf.Clamp01((float)(s?.Value(f.Metric)??0)/target.Threshold);Rows[i].image.color=i==selection?JournalStyle.Learned:Color.white;}
            var b=CurrentBoard();BoardTitle.text=b==null?L.Text(tab==2?"economy.no_event":tab==0?"economy.newcomer":"economy.monthly_tab"):tab==0?L.Text("economy.newcomer"):tab==1?L.Format("economy.monthly",b.Period):L.Language=="ko"?b.NameKo:b.NameEn;
            var rewards=b?.Rewards??(tab==0?EconomyCatalog.Current.Newcomer:tab==1?EconomyCatalog.Current.Monthly:Array.Empty<int>());

            for(var i=0;i<Slots.Length;i++)
            {
                var visible=i<rewards.Length;Slots[i].gameObject.SetActive(visible);if(!visible)continue;
                Slots[i].transition=UnityEngine.UI.Selectable.Transition.None;Slots[i].interactable=false;
                var newcomer=tab==0;var rect=(RectTransform)Slots[i].transform;rect.anchoredPosition=new Vector2(newcomer?-540+i%4*360:-630+i%7*210,newcomer?50-i/4*220:102-i/7*104);rect.sizeDelta=new Vector2(newcomer?330:196,newcomer?190:100);
                var received=b!=null&&i<b.Count;var current=b!=null&&i==b.Count&&b.Available;var gem=rewards[i]>0;
                SlotLabels[i].text=L.Format("economy.day",i+1)+"\n"+(gem?L.Format("economy.gem_reward",rewards[i]):L.Text("meta.stamp"));
                SlotMarks[i].enabled=received;SlotIcons[i].enabled=gem;Slots[i].image.color=received?JournalStyle.Learned:current?new Color32(191,151,100,255):new Color32(228,218,190,255);SlotLabels[i].color=JournalStyle.Ink;
            }
            for(var i=0;i<Tabs.Length;i++)Tabs[i].image.color=i==tab?JournalStyle.Learned:Color.white;
            Attend.gameObject.SetActive(b!=null);Attend.interactable=service.Online&&!service.Busy&&b?.Available==true;RefreshClock();
        }
        private void Update(){if(!AttendanceView.activeSelf||Time.unscaledTime<nextClock)return;nextClock=Time.unscaledTime+1;RefreshClock();}
        private void RefreshClock(){if(ResetLabel!=null)ResetLabel.text=service.Snapshot==null?L.Text("economy.server_time"):L.Format("economy.reset",Math.Floor(service.ResetSeconds/3600),Math.Floor(service.ResetSeconds%3600/60));}
    }
}
