package com.getoffmyroof.screens
{
   import com.getoffmyroof.assets.Assets;
   import com.getoffmyroof.controllers.PlayerController;
   import com.getoffmyroof.engine.GameComponents;
   import com.getoffmyroof.rewards.PlayerRewards;
   import com.getoffmyroof.ui.AchievementBox;
   import com.whatthefawk.audio.AudioManager;
   import com.whatthefawk.rewards.achievements.AchievementManager;
   import com.whatthefawk.rewards.achievements.IAchievement;
   import com.whatthefawk.screens.AScreen;
   import com.whatthefawk.screens.IScreenItem;
   import com.whatthefawk.screens.ScreenManager;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.geom.Rectangle;
   import com.getoffmyroof.rewards.achievements.EliminatePigeonAchievement;
   import com.getoffmyroof.rewards.achievements.ComboAchievement;
   import com.getoffmyroof.rewards.achievements.EarnPointsAchievement;
   import flash.geom.Matrix;
   import com.getoffmyroof.ui.GameButton;
   [Embed(source="/_assets/assets.swf", symbol="symbol473")]
   public class AchievementsScreen extends AScreen
   {
      
      public var btn_main_menu:btn_main_menu_class;
      
      public var player_stats_container:MovieClip;
      
      protected var _achievements_container:Sprite;
      
      protected var _screenManager:ScreenManager;
      
      public var achievements_container:MovieClip;
      
      protected var _player_stats_container:Sprite;
      
      protected var _audioManager:AudioManager;
      
      protected var _playerController:PlayerController;
      
      protected var _achievementManager:AchievementManager;
      
      public function AchievementsScreen(param1:IScreenItem = null)
      {
         super(param1);
         this._audioManager = GameComponents.instance.getAudioManager();
         this._screenManager = GameComponents.instance.getScreenManager();
         this._playerController = GameComponents.instance.getComponent("PlayerController");
         this._achievementManager = GameComponents.instance.getComponent("AchievementManager");
         if(!this._audioManager.isPlaying("MenuMusic"))
         {
            this._audioManager.play("MenuMusic",100,1,0,"MenuMusic");
         }
         stop();
         for(var i:int=0;i<numChildren;i++)getChildAt(i).visible=false;
         var backdrop:Sprite=new Sprite();
         backdrop.mouseEnabled=false;
         backdrop.graphics.beginFill(0x653713);
         backdrop.graphics.drawRect(0,0,VIEW_WIDTH,VIEW_HEIGHT);
         backdrop.graphics.endFill();
         addChild(backdrop);
         var frame:Sprite=new Sprite();
         frame.mouseEnabled=false;
         frame.x=2;
         frame.y=2;
         pausePlate(frame,VIEW_WIDTH-4,VIEW_HEIGHT-4,true);
         addChild(frame);
         redraw();
      }

      private function pauseText(parent:Sprite,value:String,px:Number,py:Number,w:Number,size:int,align:String="center") : void
      {
         var text:TextField=new TextField();text.defaultTextFormat=new TextFormat("Roof HUD",size,0x3C210E,true,null,null,null,null,align);
         text.embedFonts=true;text.antiAliasType="advanced";text.gridFitType="pixel";text.x=px;text.y=py;text.width=w;text.height=size+12;text.text=value;text.selectable=false;text.mouseEnabled=false;parent.addChild(text);
      }

      private function pausePlate(panel:Sprite,w:Number,h:Number,wood:Boolean=false,state:int=0) : void
      {
         var matrix:Matrix=new Matrix();matrix.createGradientBox(w,h,Math.PI/2);
         panel.graphics.clear();panel.graphics.lineStyle(2.5,0x653713);
         panel.graphics.beginGradientFill("linear",state==2?[0xE8AD47,0xF4C975]:state==1?[0xFFF6BD,0xF9C548]:wood?[0xEEA64F,0xBE712B]:[0xFFF1D4,0xF6D29A],[1,1],[0,255],matrix);
         panel.graphics.drawRoundRect(0,0,w,h,22);panel.graphics.endFill();
      }

      private function shopButton(parent:Sprite,title:String,px:Number,py:Number,w:Number,h:Number,handler:Function) : GameButton {
         var button:GameButton=new GameButton();button.x=px;button.y=py;this.pausePlate(button,w,h);this.pauseText(button,title,0,3,w,17);parent.addChild(button);if(handler!=null)button.addEventListener(MouseEvent.CLICK,handler);return button;
      }

      // The screen manager scales these layout units by 1.125 to 960 x 540.
      private const VIEW_WIDTH:Number=960/1.125;
      private const VIEW_HEIGHT:Number=540/1.125;
      private var board:Sprite;
      private var list:Sprite;
      private var thumb:Sprite;
      private var scrollOffset:Number;
      private var scrollMax:Number;
      private var thumbTravel:Number;
      private var dragStart:Number;
      private var scrollStart:Number;
      private const LIST_HEIGHT:int=340;
      private const ROW_STEP:int=57;
      private var filter:String="All";

      private function redraw() : void
      {
         if(board!=null)removeChild(board);
         board=new Sprite();
         board.x=22;board.y=13;

         board.graphics.beginFill(0,0);
         board.graphics.drawRect(18,79,776,LIST_HEIGHT);
         board.graphics.endFill();
         addChild(board);
         pauseText(board,"ACHIEVEMENTS",16,3,777,27);

         var all:Array=_achievementManager.achievements;
         var rows:Array=[];
         var earned:int=0;
         for each(var achievement:IAchievement in all)
         {
            if(achievement.isComplete)earned++;
            if(filter=="All" || (filter=="Earned" && achievement.isComplete) || (filter=="To earn" && !achievement.isComplete))
               rows.push(achievement);
         }
         if(filter=="Stats")rows=statRows();
         var tabs:Array=["All","Earned","To earn","Stats"];
         for(var i:int=0;i<tabs.length;i++)
         {
            var tab:GameButton=shopButton(board,tabs[i],18+i*145,40,135,31,chooseFilter(tabs[i]));
            if(filter==tabs[i])pausePlate(tab,135,31,false,1);
         }
         pauseText(board,earned+" / "+all.length+" earned",603,39,178,17);
         board.graphics.beginFill(0x744522);
         board.graphics.drawRoundRect(622,65,140,6,6);
         board.graphics.endFill();
         if(all.length>0 && earned>0)
         {
            board.graphics.beginFill(0xFFD665);
            board.graphics.drawRoundRect(622,65,140*earned/all.length,6,6);
            board.graphics.endFill();
         }

         list=new Sprite();
         list.x=18;
         list.y=79;
         board.addChild(list);
         board.addEventListener(MouseEvent.MOUSE_WHEEL,onWheel);
         if(rows.length==0)pauseText(list,filter=="Earned"?"No achievements earned yet":"All achievements earned",0,145,752,21);
         for(i=0;i<rows.length;i++)
         {
            var row:Sprite=new Sprite();
            row.x=2;
            row.y=2+i*ROW_STEP;
            pausePlate(row,746,52);
            list.addChild(row);
            if(filter=="Stats")
            {
               pauseText(row,rows[i][0],20,14,475,17,"left");
               pauseText(row,rows[i][1],484,13,240,19,"right");
            }
            else drawAchievement(row,rows[i]);
         }
         scrollMax=Math.max(0,rows.length*ROW_STEP-LIST_HEIGHT);
         thumb=null;
         if(scrollMax>0)
         {
            board.graphics.lineStyle();
            board.graphics.beginFill(0x744522);
            board.graphics.drawRoundRect(782,79,12,LIST_HEIGHT,12);
            board.graphics.endFill();
            thumb=new Sprite();
            thumb.x=782;
            thumb.buttonMode=true;
            var thumbHeight:Number=Math.max(32,LIST_HEIGHT*LIST_HEIGHT/(LIST_HEIGHT+scrollMax));
            thumbTravel=LIST_HEIGHT-thumbHeight;
            thumb.graphics.beginFill(0xFFE2A6);
            thumb.graphics.drawRoundRect(0,0,12,thumbHeight,12);
            thumb.graphics.endFill();
            board.addChild(thumb);
            thumb.addEventListener(MouseEvent.MOUSE_DOWN,onThumbDown);
         }
         updateScroll(0);
         shopButton(board,"Main Menu",292,426,225,30,onMainMenuClick);
      }

      private function updateScroll(value:Number) : void
      {
         scrollOffset=Math.round(Math.max(0,Math.min(scrollMax,value)));
         list.scrollRect=new Rectangle(0,scrollOffset,752,LIST_HEIGHT);
         if(thumb!=null)thumb.y=79+scrollOffset/scrollMax*thumbTravel;
      }

      private function onWheel(event:MouseEvent) : void
      {
         updateScroll(scrollOffset-event.delta*20);
      }

      private function onThumbDown(event:MouseEvent) : void
      {
         dragStart=board.mouseY;
         scrollStart=scrollOffset;
         stage.addEventListener(MouseEvent.MOUSE_MOVE,onThumbMove,false,0,true);
         stage.addEventListener(MouseEvent.MOUSE_UP,onThumbUp,false,0,true);
      }

      private function onThumbMove(event:MouseEvent) : void
      {
         updateScroll(scrollStart+(board.mouseY-dragStart)*scrollMax/thumbTravel);
      }

      private function onThumbUp(event:MouseEvent) : void
      {
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,onThumbMove);
         stage.removeEventListener(MouseEvent.MOUSE_UP,onThumbUp);
      }

      private function drawAchievement(row:Sprite,achievement:IAchievement) : void
      {
         var complete:Boolean=achievement.isComplete;
         row.graphics.lineStyle(2,0x734723);
         row.graphics.beginFill(complete?0xF5BF48:0xBDA78B);
         row.graphics.drawCircle(34,29,19);
         row.graphics.endFill();
         if(complete)
         {
            row.graphics.lineStyle(3,0x496831);
            row.graphics.moveTo(25,29);row.graphics.lineTo(31,35);row.graphics.lineTo(43,22);
         }
         else
         {
            row.graphics.lineStyle(2,0x653713);
            row.graphics.drawRoundRect(30,20,8,13,7);
            row.graphics.beginFill(0x653713);
            row.graphics.drawRoundRect(26,28,16,12,4);
            row.graphics.endFill();
         }
         pauseText(row,achievement.name,62,2,463,18,"left");
         var description:TextField=new TextField();
         description.defaultTextFormat=new TextFormat("Roof HUD",14,0x3C210E,true,null,null,null,null,"left");
         description.embedFonts=true;
         description.multiline=true;description.wordWrap=true;
         description.selectable=false;description.mouseEnabled=false;
         description.x=62;description.y=24;description.width=463;description.height=28;
         description.text=achievement.description;
         row.addChild(description);
         var rewards:PlayerRewards=_playerController.rewards;
         var progress:String="";
         if(achievement is EliminatePigeonAchievement)progress=groupDigits(rewards.totalKills)+" eliminated";
         if(achievement is ComboAchievement)progress="Best combo "+groupDigits(rewards.highCombo);
         if(achievement is EarnPointsAchievement)progress=groupDigits(rewards.totalPoints)+" points earned";
         pauseText(row,complete?"EARNED":"LOCKED",533,progress==""?13:2,193,14,"right");
         if(progress!="")pauseText(row,progress,533,23,193,15,"right");
      }

      private function groupDigits(value:Number) : String
      {
         return String(value).replace(/\B(?=(\d{3})+(?!\d))/g,",");
      }

      private function statRows() : Array
      {
         var rewards:PlayerRewards=_playerController.rewards;
         var rows:Array=[
            ["Highest Score",groupDigits(rewards.highPoints)+(rewards.highPoints>0 && rewards.highPointsLevelID?" on Day "+int(rewards.highPointsLevelID.substr(5)):"")],
            ["Highest Combo",groupDigits(rewards.highCombo)+(rewards.highCombo>0 && rewards.highComboLevelID?" on Day "+int(rewards.highComboLevelID.substr(5)):"")],
            ["Total Points Earned",groupDigits(rewards.totalPoints)],
            ["Total Pigeons Eliminated",groupDigits(rewards.totalKills)]
         ];
         var types:Array=["Pigeon","Fat Pigeon","Soldier Pigeon","Crazy Pigeon","Bomber Pigeon"];
         for each(var prefix:String in ["","Black ","Brown "])
            for each(var type:String in types)
            {
               var name:String=prefix+type;
               var count:* = rewards.killTypes[name.split(" ").join("")];
               if(count!=undefined)rows.push([name,groupDigits(count)]);
            }
         return rows;
      }

      private function chooseFilter(value:String) : Function
      {
         return function(e:Event):void{filter=value;redraw();};
      }

      protected function onMainMenuClick(e:Event) : void
      {
         _screenManager.setScreen("MainScreen");
      }
   }
}






